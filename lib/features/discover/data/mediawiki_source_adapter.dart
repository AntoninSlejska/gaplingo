import 'dart:math';

import 'package:dio/dio.dart';

import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'text_cleaner.dart';

class MediaWikiSourceAdapter implements TextSourceAdapter {
  MediaWikiSourceAdapter({
    required this.config,
    required this.languageCode,
    required this.dio,
    Random? random,
  }) : _random = random ?? Random();

  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  final LanguageSourceConfig config;
  final String languageCode;
  final Dio dio;
  final Random _random;

  String get _endpoint => '${config.baseUrl}${config.apiPath}';

  @override
  String get id => config.id;

  @override
  String get displayName => config.name;

  @override
  List<String> get supportedLanguages => [languageCode];

  @override
  String get licenseName => config.license;

  @override
  Future<List<RemoteTextPreview>> fetchLatest({
    required String languageCode,
    int limit = 20,
  }) async {
    final safeLimit = limit.clamp(1, 20);
    final category = config.featuredCategory;
    if (category != null && category.isNotEmpty) {
      final letter = _alphabet[_random.nextInt(_alphabet.length)];
      var items = await _fetchCategory(
        category: category,
        languageCode: languageCode,
        limit: safeLimit,
        startPrefix: letter,
      );
      if (items.length < 5) {
        items = await _fetchCategory(
          category: category,
          languageCode: languageCode,
          limit: safeLimit,
        );
      }
      final shuffled = List<RemoteTextPreview>.from(items)..shuffle(_random);
      return shuffled;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'action': 'query',
        'generator': 'random',
        'grnnamespace': '0',
        'grnlimit': '$safeLimit',
        'prop': 'extracts|info|pageprops',
        'ppprop': 'disambiguation',
        'exintro': '1',
        'exlimit': '$safeLimit',
        'exchars': '500',
        'explaintext': '1',
        'inprop': 'url',
        'format': 'json',
        'origin': '*',
      },
    );
    return _parsePages(response.data, languageCode: languageCode);
  }

  Future<List<RemoteTextPreview>> _fetchCategory({
    required String category,
    required String languageCode,
    required int limit,
    String? startPrefix,
  }) async {
    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'action': 'query',
        'generator': 'categorymembers',
        'gcmtitle': category,
        'gcmnamespace': '0',
        'gcmlimit': '$limit',
        'gcmstartsortkeyprefix': ?startPrefix,
        'prop': 'extracts|info|pageprops',
        'ppprop': 'disambiguation',
        'exintro': '1',
        'exlimit': '$limit',
        'exchars': '500',
        'explaintext': '1',
        'inprop': 'url',
        'format': 'json',
        'origin': '*',
      },
    );
    return _parsePages(response.data, languageCode: languageCode);
  }

  @override
  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return fetchLatest(languageCode: languageCode, limit: limit);
    }

    final safeLimit = limit.clamp(1, 20);
    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': trimmed,
        'gsrnamespace': '0',
        'gsrlimit': '$safeLimit',
        'prop': 'extracts|info|pageprops',
        'ppprop': 'disambiguation',
        'exintro': '1',
        'exlimit': '$safeLimit',
        'exchars': '500',
        'explaintext': '1',
        'inprop': 'url',
        'format': 'json',
        'origin': '*',
      },
    );
    return _parsePages(response.data, languageCode: languageCode);
  }

  @override
  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview) async {
    if (config.preferHtmlParse) {
      final parsed = await _fetchViaParseApi(preview);
      if (parsed.length >= 40) {
        return RemoteTextFull(
          sourceId: id,
          sourceName: displayName,
          sourceUrl: preview.sourceUrl,
          languageCode: preview.languageCode,
          title: preview.title,
          body: parsed,
          license: licenseName,
          author: '$displayName Contributors',
        );
      }
    }

    final queryParams = <String, dynamic>{
      'action': 'query',
      'prop': 'extracts|info',
      'explaintext': '1',
      'inprop': 'url',
      'format': 'json',
      'origin': '*',
    };

    if (preview.remoteId != null && preview.remoteId!.isNotEmpty) {
      queryParams['pageids'] = preview.remoteId;
    } else {
      queryParams['titles'] = preview.title;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: queryParams,
    );

    final pagesMap =
        (response.data?['query'] as Map<String, dynamic>?)?['pages']
            as Map<String, dynamic>?;
    if (pagesMap == null || pagesMap.isEmpty) {
      throw StateError('Article not found on $displayName');
    }

    final page = pagesMap.values.first as Map<String, dynamic>;
    final rawExtract = page['extract'] as String? ?? '';
    var cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);

    if (cleaned.length < 80) {
      final parsed = await _fetchViaParseApi(preview);
      if (parsed.length >= 80) {
        cleaned = parsed;
      }
    }

    final body = cleaned.isNotEmpty ? cleaned : preview.excerpt;

    return RemoteTextFull(
      sourceId: id,
      sourceName: displayName,
      sourceUrl: (page['fullurl'] as String?) ?? preview.sourceUrl,
      languageCode: preview.languageCode,
      title: (page['title'] as String?) ?? preview.title,
      body: body,
      license: licenseName,
      author: '$displayName Contributors',
    );
  }

  Future<String> _fetchViaParseApi(RemoteTextPreview preview) async {
    final params = <String, dynamic>{
      'action': 'parse',
      'prop': 'text',
      'disableeditsection': '1',
      'format': 'json',
      'origin': '*',
    };
    if (preview.remoteId != null && preview.remoteId!.isNotEmpty) {
      params['pageid'] = preview.remoteId;
    } else {
      params['page'] = preview.title;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: params,
    );
    final parseMap = response.data?['parse'] as Map<String, dynamic>?;
    final textMap = parseMap?['text'] as Map<String, dynamic>?;
    final html = textMap?['*'] as String? ?? '';
    if (html.isEmpty) return '';
    return TextCleaner.cleanMediaWikiHtml(html);
  }

  @override
  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  }) async {
    final uri = Uri.tryParse(sourceUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    final title = segments.isNotEmpty
        ? Uri.decodeComponent(segments.last).replaceAll('_', ' ')
        : '';
    if (title.isEmpty) {
      throw ArgumentError('Cannot determine article title from $sourceUrl');
    }
    return fetchFull(
      RemoteTextPreview(
        sourceId: id,
        sourceName: displayName,
        sourceUrl: sourceUrl,
        languageCode: languageCode,
        title: title,
        excerpt: '',
        license: licenseName,
      ),
    );
  }

  List<RemoteTextPreview> _parsePages(
    Map<String, dynamic>? data, {
    required String languageCode,
  }) {
    final query = data?['query'] as Map<String, dynamic>?;
    final pagesMap = query?['pages'] as Map<String, dynamic>?;
    if (pagesMap == null || pagesMap.isEmpty) {
      return const [];
    }

    final pages = pagesMap.values.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) {
        final idxA = a['index'] as int? ?? 9999;
        final idxB = b['index'] as int? ?? 9999;
        return idxA.compareTo(idxB);
      });

    final results = <RemoteTextPreview>[];
    for (final page in pages) {
      if (page.containsKey('missing')) continue;
      final pageProps = page['pageprops'] as Map<String, dynamic>?;
      if (pageProps != null && pageProps.containsKey('disambiguation')) {
        continue;
      }

      final title = (page['title'] as String? ?? '').trim();
      if (title.isEmpty || _isUnwantedPage(title)) continue;

      final rawExtract = page['extract'] as String? ?? '';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
      if (_isUnwantedExtract(cleaned)) continue;
      if (cleaned.length < 80 && !config.allowEmptyPreviewExtract) continue;

      final excerpt = cleaned.isNotEmpty ? cleaned : config.description;
      final url = (page['fullurl'] as String?) ??
          '${config.baseUrl}/wiki/${Uri.encodeComponent(title.replaceAll(' ', '_'))}';

      results.add(
        RemoteTextPreview(
          sourceId: id,
          sourceName: displayName,
          sourceUrl: url,
          languageCode: languageCode,
          title: title,
          excerpt: excerpt,
          license: licenseName,
          author: '$displayName Contributors',
          remoteId: page['pageid']?.toString(),
        ),
      );
    }
    return results;
  }

  static bool _isUnwantedPage(String title) {
    final lower = title.toLowerCase();
    return lower.contains('begriffsklärung') ||
        lower.contains('(disambiguation)') ||
        lower.startsWith('liste der ') ||
        lower.startsWith('list of ');
  }

  static bool _isUnwantedExtract(String cleaned) {
    final lower = cleaned.toLowerCase();
    return lower.startsWith('english-language translations of ') ||
        lower.contains('may refer to:');
  }
}
