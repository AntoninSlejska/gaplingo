import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'mediawiki_source_adapter.dart';
import 'source_adapter_registry.dart';

class UrlImportService {
  UrlImportService({
    required this.dio,
    required this.packs,
  });

  final Dio dio;
  final Map<String, LanguagePack> packs;

  Future<RemoteTextFull> fetchArticleFromUrl({
    required String rawUrl,
    required String fallbackLanguageCode,
  }) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.trim().isEmpty) {
      throw const FormatException('Invalid HTTP(S) URL');
    }

    final host = uri.host.toLowerCase();

    for (final pack in packs.values) {
      for (final source in pack.sources) {
        final sourceHost = Uri.tryParse(source.baseUrl)?.host.toLowerCase();
        if (sourceHost == host) {
          final adapter = SourceAdapterRegistry.buildAdapter(
            config: source,
            languageCode: pack.code,
            dio: dio,
          );
          if (adapter != null) {
            return adapter.fetchByUrl(
              languageCode: pack.code,
              sourceUrl: uri.toString(),
            );
          }
        }
      }
    }

    if (_isMediaWikiArticleUri(uri)) {
      final inferredLang = _inferLanguageFromHost(host, fallbackLanguageCode);
      final config = LanguageSourceConfig(
        id: 'mediawiki_url',
        name: uri.host,
        description: uri.host,
        license: 'CC BY-SA / Public Domain',
        baseUrl: '${uri.scheme}://${uri.host}',
        adapterType: 'mediawiki',
        apiPath: host == 'klexikon.zum.de' ? '/api.php' : '/w/api.php',
        preferHtmlParse: host.contains('wikisource'),
      );
      final adapter = MediaWikiSourceAdapter(
        config: config,
        languageCode: inferredLang,
        dio: dio,
      );
      return adapter.fetchByUrl(
        languageCode: inferredLang,
        sourceUrl: uri.toString(),
      );
    }

    throw UnsupportedError('Unsupported URL host: ${uri.host}');
  }

  static bool _isMediaWikiArticleUri(Uri uri) {
    final host = uri.host.toLowerCase();
    final isKnownMediaWikiHost = host.endsWith('.wikipedia.org') ||
        host.endsWith('.wikisource.org') ||
        host.endsWith('.wikinews.org') ||
        host == 'klexikon.zum.de';
    return isKnownMediaWikiHost && uri.pathSegments.contains('wiki');
  }

  static String _inferLanguageFromHost(String host, String fallback) {
    if (host == 'klexikon.zum.de') return 'de';
    final parts = host.split('.');
    if (parts.isNotEmpty) {
      final sub = parts.first;
      if (sub == 'simple' || sub == 'en') return 'en';
      if (sub == 'de') return 'de';
    }
    return fallback;
  }
}

final urlImportServiceProvider = Provider<UrlImportService>((ref) {
  final dio = ref.watch(dioProvider);
  final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
  return UrlImportService(dio: dio, packs: packs);
});
