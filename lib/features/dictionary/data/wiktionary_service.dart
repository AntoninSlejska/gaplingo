import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/wiktionary_entry.dart';
import 'wiktionary_parser.dart';

class WiktionaryService {
  WiktionaryService({required this.dio});

  final Dio dio;
  final Map<String, WiktionaryEntry?> _cache = {};
  final Map<String, List<String>> _audioCache = {};

  static const int _maxCacheEntries = 200;
  static final RegExp _trimEdgePunctRegex = RegExp(
    r"^[^\p{L}\p{M}]+|[^\p{L}\p{M}]+$",
    unicode: true,
  );
  static final RegExp _frElisionPrefixRegex = RegExp(
    r"^(?:jusqu|lorsqu|puisqu|quoiqu|qu|[cdjlmnst])['’](.+)$",
    caseSensitive: false,
  );

  static String normalizeWord(String raw) {
    return raw.trim().replaceAll(_trimEdgePunctRegex, '').trim();
  }

  /// Orders case candidates appropriately by language: German prioritizes exact
  /// case (for capitalized nouns) before lowercase fallback; other languages
  /// try lowercase first to avoid Proper Noun-only pages when lowercased senses exist.
  static List<String> lookupCandidates(String word, String textLanguageCode) {
    final clean = normalizeWord(word);
    if (clean.isEmpty) return const [];
    final lower = clean.toLowerCase();
    if (textLanguageCode.toLowerCase() == 'de') {
      return [clean, if (lower != clean) lower];
    }
    final candidates = [lower, if (lower != clean) clean];
    if (textLanguageCode.toLowerCase() == 'fr') {
      for (final source in [lower, if (lower != clean) clean]) {
        final match = _frElisionPrefixRegex.firstMatch(source);
        final stem = match?.group(1)?.trim();
        if (stem != null && stem.length >= 2 && !candidates.contains(stem)) {
          candidates.add(stem);
        }
      }
    }
    return candidates;
  }

  static Uri fallbackWebUrl({
    required String word,
    required String uiLocaleCode,
  }) {
    final clean = normalizeWord(word);
    final host = switch (uiLocaleCode.toLowerCase()) {
      'fr' => 'fr.wiktionary.org',
      'de' => 'de.wiktionary.org',
      'cs' => 'cs.wiktionary.org',
      _ => 'en.wiktionary.org',
    };
    return Uri.parse(
      'https://$host/wiki/${Uri.encodeComponent(clean.isEmpty ? word.trim() : clean)}',
    );
  }

  Future<WiktionaryEntry?> lookup({
    required String word,
    required String textLanguageCode,
    required String uiLocaleCode,
  }) async {
    final clean = normalizeWord(word);
    if (clean.isEmpty) return null;

    final langCode = textLanguageCode.toLowerCase();
    final uiCode = uiLocaleCode.toLowerCase();
    final cacheKey = '$uiCode|$langCode|$clean';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    final candidates = lookupCandidates(clean, langCode);
    WiktionaryEntry? entry;

    if (uiCode == 'de') {
      entry = await _lookupDeWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
      entry ??= await _lookupEnWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
    } else if (uiCode == 'fr') {
      entry = await _lookupFrWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
      entry ??= await _lookupEnWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
    } else if (uiCode == 'cs') {
      entry = await _lookupCsWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
      entry ??= await _lookupEnWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
    } else {
      entry = await _lookupEnWiktionary(
        candidates: candidates,
        textLanguageCode: langCode,
      );
    }

    _putCache(cacheKey, entry);
    return entry;
  }

  void _putCache(String key, WiktionaryEntry? value) {
    if (_cache.length >= _maxCacheEntries && !_cache.containsKey(key)) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = value;
  }

  Future<List<String>> lookupEnAudioUrls({
    required String headword,
    required String textLanguageCode,
  }) async {
    final clean = normalizeWord(headword);
    if (clean.isEmpty) return const [];
    final langCode = textLanguageCode.toLowerCase();
    final cacheKey = 'en|$langCode|$clean';
    if (_audioCache.containsKey(cacheKey)) {
      return _audioCache[cacheKey]!;
    }

    var urls = const <String>[];
    try {
      final response = await dio.get<Map<String, dynamic>>(
        'https://en.wiktionary.org/w/api.php',
        queryParameters: {
          'action': 'parse',
          'page': clean,
          'prop': 'text',
          'redirects': '1',
          'format': 'json',
          'formatversion': '2',
          'origin': '*',
        },
      );
      final data = response.data;
      if (data != null) {
        urls = WiktionaryParser.extractEnAudioUrls(
          data: data,
          textLanguageCode: langCode,
        );
      }
    } catch (_) {
      urls = const [];
    }

    if (_audioCache.length >= _maxCacheEntries &&
        !_audioCache.containsKey(cacheKey)) {
      _audioCache.remove(_audioCache.keys.first);
    }
    _audioCache[cacheKey] = urls;
    return urls;
  }

  Future<WiktionaryEntry?> _lookupEnWiktionary({
    required List<String> candidates,
    required String textLanguageCode,
  }) async {
    for (final candidate in candidates) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          'https://en.wiktionary.org/api/rest_v1/page/definition/${Uri.encodeComponent(candidate)}',
        );
        final data = response.data;
        if (data == null) continue;
        final parsed = WiktionaryParser.parseEnRestResponse(
          data: data,
          headword: candidate,
          textLanguageCode: textLanguageCode,
        );
        if (parsed != null) return parsed;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          continue;
        }
        rethrow;
      }
    }
    return null;
  }

  Future<WiktionaryEntry?> _lookupDeWiktionary({
    required List<String> candidates,
    required String textLanguageCode,
  }) async {
    for (final candidate in candidates) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          'https://de.wiktionary.org/w/api.php',
          queryParameters: {
            'action': 'parse',
            'page': candidate,
            'prop': 'text',
            'redirects': '1',
            'format': 'json',
            'formatversion': '2',
            'origin': '*',
          },
        );
        final data = response.data;
        if (data == null) continue;
        final parsed = WiktionaryParser.parseDeParseResponse(
              data: data,
              headword: candidate,
              textLanguageCode: textLanguageCode,
            ) ??
            (data.containsKey('query')
                ? WiktionaryParser.parseDeActionExtract(
                    data: data,
                    headword: candidate,
                    textLanguageCode: textLanguageCode,
                  )
                : null);
        if (parsed != null) return parsed;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          continue;
        }
        rethrow;
      }
    }
    return null;
  }
  Future<WiktionaryEntry?> _lookupFrWiktionary({
    required List<String> candidates,
    required String textLanguageCode,
  }) async {
    for (final candidate in candidates) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          'https://fr.wiktionary.org/w/api.php',
          queryParameters: {
            'action': 'parse',
            'page': candidate,
            'prop': 'text',
            'redirects': '1',
            'format': 'json',
            'formatversion': '2',
            'origin': '*',
          },
        );
        final data = response.data;
        if (data == null) continue;
        final parsed = WiktionaryParser.parseFrParseResponse(
          data: data,
          headword: candidate,
          textLanguageCode: textLanguageCode,
        );
        if (parsed != null) return parsed;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          continue;
        }
        rethrow;
      }
    }
    return null;
  }

  Future<WiktionaryEntry?> _lookupCsWiktionary({
    required List<String> candidates,
    required String textLanguageCode,
  }) async {
    for (final candidate in candidates) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          'https://cs.wiktionary.org/w/api.php',
          queryParameters: {
            'action': 'parse',
            'page': candidate,
            'prop': 'text',
            'redirects': '1',
            'format': 'json',
            'formatversion': '2',
            'origin': '*',
          },
        );
        final data = response.data;
        if (data == null) continue;
        final parsed = WiktionaryParser.parseCsParseResponse(
          data: data,
          headword: candidate,
          textLanguageCode: textLanguageCode,
        );
        if (parsed != null) return parsed;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          continue;
        }
        rethrow;
      }
    }
    return null;
  }
}

final wiktionaryServiceProvider = Provider<WiktionaryService>((ref) {
  return WiktionaryService(dio: ref.watch(dioProvider));
});
