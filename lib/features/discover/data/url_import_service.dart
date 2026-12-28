import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' as html_parser;

import '../../../core/database/database_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'mediawiki_source_adapter.dart';
import 'public_url_validator.dart';
import 'source_adapter_registry.dart';
import 'text_cleaner.dart';
import 'web_article_extractor.dart';

class UrlImportService {
  UrlImportService({
    required this.dio,
    required this.packs,
    this.corsProxyBaseUrl,
    @visibleForTesting bool? isWebOverride,
  }) : _isWeb = isWebOverride ?? kIsWeb;

  static const String personalStudyLicense = 'Personal Study (Imported URL)';
  static const int maxHtmlBytes = 10 * 1024 * 1024;
  static const Set<int> _authOrPaywallStatuses = {401, 402, 403, 407, 451};

  final Dio dio;
  final Map<String, LanguagePack> packs;
  final String? corsProxyBaseUrl;
  final bool _isWeb;

  bool get hasCorsProxy => (corsProxyBaseUrl?.trim().isNotEmpty ?? false);

  Future<RemoteTextFull> fetchArticleFromUrl({
    required String rawUrl,
    required String fallbackLanguageCode,
  }) async {
    final uri = PublicUrlValidator.validate(rawUrl);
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

    return _fetchGenericWebPage(
      uri: uri,
      fallbackLanguageCode: fallbackLanguageCode,
    );
  }

  Future<RemoteTextFull> _fetchGenericWebPage({
    required Uri uri,
    required String fallbackLanguageCode,
  }) async {
    ({String bodyText, Uri finalUri, bool isPlainText}) result;

    try {
      result = await _performPublicGet(uri, isProxyRequest: false);
    } on UrlImportException catch (e) {
      if (e.kind == UrlImportErrorKind.corsBlocked && _isWeb) {
        final wpArticle = await _tryWordPressRestFallback(
          uri: uri,
          fallbackLanguageCode: fallbackLanguageCode,
        );
        if (wpArticle != null) {
          return wpArticle;
        }
        final proxy = corsProxyBaseUrl?.trim() ?? '';
        if (proxy.isNotEmpty) {
          final proxyBase = PublicUrlValidator.validate(proxy);
          final proxyUri = proxyBase.replace(
            queryParameters: {
              ...proxyBase.queryParameters,
              'url': uri.toString(),
            },
          );
          result = await _performPublicGet(
            proxyUri,
            isProxyRequest: true,
            originalTargetUri: uri,
          );
        } else {
          rethrow;
        }
      } else {
        rethrow;
      }
    }

    final effectiveUri = result.finalUri;

    final extracted = result.isPlainText
        ? WebArticleExtractor.extractPlainText(
            result.bodyText,
            sourceUri: effectiveUri,
          )
        : WebArticleExtractor.extractHtml(
            result.bodyText,
            sourceUri: effectiveUri,
          );

    final hintedLang = extracted.languageHint;
    final resolvedLang = (hintedLang != null && packs.containsKey(hintedLang))
        ? hintedLang
        : fallbackLanguageCode;

    return RemoteTextFull(
      sourceId: 'web_url',
      sourceName: extracted.sourceName,
      sourceUrl: effectiveUri.toString(),
      languageCode: resolvedLang,
      title: extracted.title,
      body: extracted.body,
      license: personalStudyLicense,
      author: extracted.author,
    );
  }

  static const int _maxRedirects = 5;

  Future<({String bodyText, Uri finalUri, bool isPlainText})> _performPublicGet(
    Uri initialUri, {
    required bool isProxyRequest,
    Uri? originalTargetUri,
  }) async {
    if (_isWeb) {
      return _performWebGet(
        initialUri,
        isProxyRequest: isProxyRequest,
        originalTargetUri: originalTargetUri,
      );
    }
    return _performNativeStreamGet(
      initialUri,
      isProxyRequest: isProxyRequest,
      originalTargetUri: originalTargetUri,
    );
  }

  void _validateResponseStatus(
    int statusCode, {
    required bool isProxyRequest,
    String? proxyErrorKind,
  }) {
    if (isProxyRequest && proxyErrorKind == 'private_url') {
      throw const UrlImportException(
        UrlImportErrorKind.privateNetworkBlocked,
        'Local and private network addresses are blocked.',
      );
    }
    if (statusCode == 413) {
      throw const UrlImportException(
        UrlImportErrorKind.responseTooLarge,
        'The page exceeds the 10 MB import limit.',
      );
    }
    if (statusCode == 415) {
      throw const UrlImportException(
        UrlImportErrorKind.unsupportedContentType,
        'Unsupported content type.',
      );
    }
    if (_authOrPaywallStatuses.contains(statusCode)) {
      if (isProxyRequest && statusCode == 403 && proxyErrorKind != 'paywall') {
        throw const UrlImportException(
          UrlImportErrorKind.networkError,
          'The CORS proxy denied this request.',
        );
      }
      throw UrlImportException(
        UrlImportErrorKind.paywallOrLoginRequired,
        'The page returned HTTP $statusCode and may require login or a subscription.',
      );
    }
    if (statusCode < 200 || statusCode >= 300) {
      throw UrlImportException(
        UrlImportErrorKind.networkError,
        'The page returned HTTP $statusCode.',
      );
    }
  }

  Uri _resolveProxyFinalUri(
    Headers headers, {
    required Uri fallbackUri,
    Uri? originalTargetUri,
  }) {
    final rawFinalUrl = headers.value('x-gaplingo-final-url')?.trim() ?? '';
    if (rawFinalUrl.isEmpty) {
      return originalTargetUri ?? fallbackUri;
    }
    final resolvedFinalUri = PublicUrlValidator.validate(rawFinalUrl);
    if (originalTargetUri != null &&
        PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
          originalTargetUri,
          resolvedFinalUri,
        )) {
      throw const UrlImportException(
        UrlImportErrorKind.paywallOrLoginRequired,
        'This page redirected to a login or subscription page.',
      );
    }
    return resolvedFinalUri;
  }

  bool _validateHeaders(Headers headers) {
    final rawLength = headers.value(Headers.contentLengthHeader);
    final declaredBytes = rawLength != null ? int.tryParse(rawLength) : null;
    if (declaredBytes != null && declaredBytes > maxHtmlBytes) {
      throw const UrlImportException(
        UrlImportErrorKind.responseTooLarge,
        'The page exceeds the 10 MB import limit.',
      );
    }

    final contentType = (headers.value(Headers.contentTypeHeader) ?? '')
        .split(';')
        .first
        .trim()
        .toLowerCase();
    final isHtml = contentType.isEmpty ||
        contentType == 'text/html' ||
        contentType == 'application/xhtml+xml';
    final isPlainText = contentType == 'text/plain';
    if (!isHtml && !isPlainText) {
      throw UrlImportException(
        UrlImportErrorKind.unsupportedContentType,
        'Unsupported content type: $contentType',
      );
    }
    return isPlainText;
  }

  Future<({String bodyText, Uri finalUri, bool isPlainText})>
      _performNativeStreamGet(
    Uri initialUri, {
    required bool isProxyRequest,
    Uri? originalTargetUri,
  }) async {
    var currentUri = initialUri;

    for (var hop = 0; hop <= _maxRedirects; hop++) {
      Response<ResponseBody> response;
      try {
        response = await dio.get<ResponseBody>(
          currentUri.toString(),
          options: Options(
            responseType: ResponseType.stream,
            followRedirects: false,
            headers: const {
              'Accept': 'text/html,application/xhtml+xml,text/plain;q=0.9',
            },
            extra: const {'withCredentials': false},
            validateStatus: (status) => status != null && status < 600,
          ),
        );
      } on DioException catch (e) {
        throw UrlImportException(
          UrlImportErrorKind.networkError,
          e.message ?? 'Could not fetch URL.',
        );
      }

      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 300 && statusCode < 400) {
        final location = response.headers.value('location');
        final body = response.data;
        if (body != null) {
          await body.stream.drain<void>();
        }
        if (location == null || location.trim().isEmpty || hop == _maxRedirects) {
          throw const UrlImportException(
            UrlImportErrorKind.networkError,
            'Too many or invalid redirects.',
          );
        }
        final nextUri = currentUri.resolve(location.trim());
        PublicUrlValidator.validate(nextUri.toString());
        if (!isProxyRequest &&
            PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
              initialUri,
              nextUri,
            )) {
          throw const UrlImportException(
            UrlImportErrorKind.paywallOrLoginRequired,
            'This page redirected to a login or subscription page.',
          );
        }
        currentUri = nextUri;
        continue;
      }

      final streamBody = response.data;
      final proxyErrorKind =
          response.headers.value('x-gaplingo-error-kind')?.trim().toLowerCase();
      _validateResponseStatus(
        statusCode,
        isProxyRequest: isProxyRequest,
        proxyErrorKind: proxyErrorKind,
      );
      final isPlainText = _validateHeaders(response.headers);
      final Uri effectiveUri;
      if (isProxyRequest) {
        effectiveUri = _resolveProxyFinalUri(
          response.headers,
          fallbackUri: currentUri,
          originalTargetUri: originalTargetUri,
        );
      } else {
        effectiveUri = (response.realUri.hasScheme &&
                response.realUri.host.isNotEmpty)
            ? response.realUri
            : currentUri;
        if (effectiveUri != currentUri) {
          PublicUrlValidator.validate(effectiveUri.toString());
          if (PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
            initialUri,
            effectiveUri,
          )) {
            throw const UrlImportException(
              UrlImportErrorKind.paywallOrLoginRequired,
              'This page redirected to a login or subscription page.',
            );
          }
        }
      }

      final builder = BytesBuilder(copy: false);
      if (streamBody != null) {
        var totalBytes = 0;
        await for (final chunk in streamBody.stream) {
          totalBytes += chunk.length;
          if (totalBytes > maxHtmlBytes) {
            throw const UrlImportException(
              UrlImportErrorKind.responseTooLarge,
              'The page exceeds the 10 MB import limit.',
            );
          }
          builder.add(chunk);
        }
      }

      return (
        bodyText: utf8.decode(builder.takeBytes(), allowMalformed: true),
        finalUri: effectiveUri,
        isPlainText: isPlainText,
      );
    }

    throw const UrlImportException(
      UrlImportErrorKind.networkError,
      'Too many redirects.',
    );
  }

  Future<({String bodyText, Uri finalUri, bool isPlainText})> _performWebGet(
    Uri initialUri, {
    required bool isProxyRequest,
    Uri? originalTargetUri,
  }) async {
    Response<String> response;
    try {
      response = await dio.get<String>(
        initialUri.toString(),
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: true,
          maxRedirects: _maxRedirects,
          headers: const {
            'Accept': 'text/html,application/xhtml+xml,text/plain;q=0.9',
          },
          extra: const {'withCredentials': false},
          validateStatus: (status) => status != null && status < 600,
        ),
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError && e.response == null) {
        throw const UrlImportException(
          UrlImportErrorKind.corsBlocked,
          'This website blocks direct browser requests (CORS).',
        );
      }
      throw UrlImportException(
        UrlImportErrorKind.networkError,
        e.message ?? 'Could not fetch URL.',
      );
    }

    final proxyErrorKind =
        response.headers.value('x-gaplingo-error-kind')?.trim().toLowerCase();
    _validateResponseStatus(
      response.statusCode ?? 0,
      isProxyRequest: isProxyRequest,
      proxyErrorKind: proxyErrorKind,
    );
    final isPlainText = _validateHeaders(response.headers);
    final Uri finalUri;
    if (isProxyRequest) {
      finalUri = _resolveProxyFinalUri(
        response.headers,
        fallbackUri: initialUri,
        originalTargetUri: originalTargetUri,
      );
    } else {
      finalUri = (response.realUri.hasScheme &&
              response.realUri.host.isNotEmpty)
          ? response.realUri
          : initialUri;
      PublicUrlValidator.validate(finalUri.toString());
      if (PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
        initialUri,
        finalUri,
      )) {
        throw const UrlImportException(
          UrlImportErrorKind.paywallOrLoginRequired,
          'This page redirected to a login or subscription page.',
        );
      }
    }

    final data = response.data ?? '';
    if (utf8.encode(data).length > maxHtmlBytes) {
      throw const UrlImportException(
        UrlImportErrorKind.responseTooLarge,
        'The page exceeds the 10 MB import limit.',
      );
    }

    return (
      bodyText: data,
      finalUri: finalUri,
      isPlainText: isPlainText,
    );
  }

  static final RegExp _staticFileExtRegex =
      RegExp(r'\.[a-z0-9]{2,5}$', caseSensitive: false);
  static final RegExp _twoLetterLangRegex =
      RegExp(r'^[a-z]{2}$', caseSensitive: false);

  static String _normalizeHost(String host) =>
      host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');

  static String _normalizePath(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '/';
    return trimmed.endsWith('/') && trimmed.length > 1
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  /// Falls back to the public WordPress REST API when a site blocks direct
  /// HTML fetches via CORS (WordPress commonly allows cross-origin `wp-json`).
  Future<RemoteTextFull?> _tryWordPressRestFallback({
    required Uri uri,
    required String fallbackLanguageCode,
  }) async {
    final segments = uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
    if (segments.isEmpty) return null;

    String slug;
    try {
      slug = Uri.decodeComponent(segments.last).trim();
    } catch (_) {
      slug = segments.last.trim();
    }
    if (slug.length < 2 || _staticFileExtRegex.hasMatch(slug)) return null;

    final encodedSlug = Uri.encodeQueryComponent(slug);
    final portSuffix = uri.hasPort ? ':${uri.port}' : '';
    final baseOrigin = '${uri.scheme}://${uri.host}$portSuffix';
    final endpoints = <String>[
      '$baseOrigin/wp-json/wp/v2/posts?slug=$encodedSlug&_fields=link,title,content',
      if (segments.length >= 2 && _twoLetterLangRegex.hasMatch(segments.first))
        '$baseOrigin/${segments.first.toLowerCase()}/wp-json/wp/v2/posts?slug=$encodedSlug&_fields=link,title,content',
    ];

    final targetHost = _normalizeHost(uri.host);
    final targetPath = _normalizePath(uri.path);

    for (final endpoint in endpoints) {
      Response<dynamic> response;
      try {
        response = await dio.get<dynamic>(
          endpoint,
          options: Options(
            responseType: ResponseType.json,
            headers: const {'Accept': 'application/json'},
            extra: const {'withCredentials': false},
            validateStatus: (status) => status != null && status < 500,
          ),
        );
      } on DioException {
        continue;
      } on FormatException {
        continue;
      }

      if (response.statusCode != 200 || response.data is! List) continue;
      final items = (response.data as List).whereType<Map>();
      if (items.isEmpty) continue;

      Map? exactMatch;
      Map? hostMatch;
      for (final item in items) {
        final rawItemLink = item['link'];
        final linkStr = rawItemLink is String ? rawItemLink.trim() : '';
        final linkUri = Uri.tryParse(linkStr);
        if (linkUri == null || _normalizeHost(linkUri.host) != targetHost) {
          continue;
        }
        hostMatch ??= item;
        if (_normalizePath(linkUri.path) == targetPath) {
          exactMatch = item;
          break;
        }
      }

      final post = exactMatch ?? hostMatch;
      if (post == null) continue;

      final rawContent = post['content'];
      final contentMap = rawContent is Map ? rawContent : null;
      if (contentMap?['protected'] == true) {
        throw const UrlImportException(
          UrlImportErrorKind.paywallOrLoginRequired,
          'This article is password-protected.',
        );
      }

      final rawRenderedContent = contentMap?['rendered'];
      final rawContentHtml =
          rawRenderedContent is String ? rawRenderedContent : '';
      final body = TextCleaner.cleanHtmlToPlainText(rawContentHtml);
      if (body.length < 40) continue;

      final rawTitle = post['title'];
      final titleMap = rawTitle is Map ? rawTitle : null;
      final rawRenderedTitle = titleMap?['rendered'];
      final rawTitleHtml = rawRenderedTitle is String ? rawRenderedTitle : '';
      final parsedTitle = (html_parser.parseFragment(rawTitleHtml).text ?? '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final sourceName = _normalizeHost(uri.host);
      final title = parsedTitle.isNotEmpty
          ? parsedTitle
          : (slug.isNotEmpty ? slug.replaceAll('-', ' ') : sourceName);

      var resolvedUrl = uri.toString();
      final rawPostLink = post['link'];
      final rawLink = rawPostLink is String ? rawPostLink.trim() : '';
      if (rawLink.isNotEmpty) {
        try {
          resolvedUrl = PublicUrlValidator.validate(rawLink).toString();
        } catch (_) {
          // Keep original validated URL if post link fails validation.
        }
      }

      final prefix = segments.first.toLowerCase();
      final resolvedLang =
          packs.containsKey(prefix) ? prefix : fallbackLanguageCode;

      return RemoteTextFull(
        sourceId: 'web_url',
        sourceName: sourceName,
        sourceUrl: resolvedUrl,
        languageCode: resolvedLang,
        title: title,
        body: body,
        license: personalStudyLicense,
      );
    }

    return null;
  }

  static bool _isMediaWikiArticleUri(Uri uri) {
    final host = uri.host.toLowerCase();
    final isKnownMediaWikiHost = host.endsWith('.wikipedia.org') ||
        host.endsWith('.wikisource.org') ||
        host.endsWith('.wikinews.org') ||
        host == 'klexikon.zum.de' ||
        host == 'fr.vikidia.org';
    return isKnownMediaWikiHost && uri.pathSegments.contains('wiki');
  }

  static String _inferLanguageFromHost(String host, String fallback) {
    if (host == 'klexikon.zum.de') return 'de';
    if (host == 'fr.vikidia.org') return 'fr';
    final parts = host.split('.');
    if (parts.isNotEmpty) {
      final sub = parts.first;
      if (sub == 'simple' || sub == 'en') return 'en';
      if (sub == 'fr') return 'fr';
      if (sub == 'de') return 'de';
      if (sub == 'cs') return 'cs';
    }
    return fallback;
  }
}

final urlImportServiceProvider = Provider<UrlImportService>((ref) {
  final dio = ref.watch(dioProvider);
  final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
  const rawProxy = String.fromEnvironment('CORS_PROXY_URL');
  return UrlImportService(
    dio: dio,
    packs: packs,
    corsProxyBaseUrl: rawProxy.trim().isEmpty ? null : rawProxy.trim(),
  );
});
