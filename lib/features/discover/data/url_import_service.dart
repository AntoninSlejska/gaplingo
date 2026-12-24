import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'mediawiki_source_adapter.dart';
import 'public_url_validator.dart';
import 'source_adapter_registry.dart';
import 'web_article_extractor.dart';

class UrlImportService {
  UrlImportService({
    required this.dio,
    required this.packs,
    this.corsProxyBaseUrl,
  });

  static const String personalStudyLicense = 'Personal Study (Imported URL)';
  static const int maxHtmlBytes = 2 * 1024 * 1024;
  static const Set<int> _authOrPaywallStatuses = {401, 402, 403, 407, 451};

  final Dio dio;
  final Map<String, LanguagePack> packs;
  final String? corsProxyBaseUrl;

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
    var usedProxy = false;
    ({String bodyText, Uri finalUri, bool isPlainText}) result;

    try {
      result = await _performPublicGet(uri, isProxyRequest: false);
    } on UrlImportException catch (e) {
      final proxy = corsProxyBaseUrl?.trim() ?? '';
      if (e.kind == UrlImportErrorKind.corsBlocked &&
          kIsWeb &&
          proxy.isNotEmpty) {
        final proxyBase = PublicUrlValidator.validate(proxy);
        final proxyUri = proxyBase.replace(
          queryParameters: {
            ...proxyBase.queryParameters,
            'url': uri.toString(),
          },
        );
        usedProxy = true;
        result = await _performPublicGet(proxyUri, isProxyRequest: true);
      } else {
        rethrow;
      }
    }

    final effectiveUri = usedProxy ? uri : result.finalUri;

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
  }) async {
    if (kIsWeb) {
      return _performWebGet(initialUri, isProxyRequest: isProxyRequest);
    }
    return _performNativeStreamGet(initialUri, isProxyRequest: isProxyRequest);
  }

  void _validateResponseStatus(int statusCode, {required bool isProxyRequest}) {
    if (statusCode == 413) {
      throw const UrlImportException(
        UrlImportErrorKind.responseTooLarge,
        'The page exceeds the 2 MB import limit.',
      );
    }
    if (statusCode == 415) {
      throw const UrlImportException(
        UrlImportErrorKind.unsupportedContentType,
        'Unsupported content type.',
      );
    }
    if (_authOrPaywallStatuses.contains(statusCode)) {
      if (isProxyRequest && statusCode == 403) {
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

  bool _validateHeaders(Headers headers) {
    final rawLength = headers.value(Headers.contentLengthHeader);
    final declaredBytes = rawLength != null ? int.tryParse(rawLength) : null;
    if (declaredBytes != null && declaredBytes > maxHtmlBytes) {
      throw const UrlImportException(
        UrlImportErrorKind.responseTooLarge,
        'The page exceeds the 2 MB import limit.',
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
      _validateResponseStatus(statusCode, isProxyRequest: isProxyRequest);
      final isPlainText = _validateHeaders(response.headers);
      final effectiveUri = (!isProxyRequest &&
              response.realUri.hasScheme &&
              response.realUri.host.isNotEmpty)
          ? response.realUri
          : currentUri;
      if (!isProxyRequest && effectiveUri != currentUri) {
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

      final builder = BytesBuilder(copy: false);
      if (streamBody != null) {
        var totalBytes = 0;
        await for (final chunk in streamBody.stream) {
          totalBytes += chunk.length;
          if (totalBytes > maxHtmlBytes) {
            throw const UrlImportException(
              UrlImportErrorKind.responseTooLarge,
              'The page exceeds the 2 MB import limit.',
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

    _validateResponseStatus(
      response.statusCode ?? 0,
      isProxyRequest: isProxyRequest,
    );
    final isPlainText = _validateHeaders(response.headers);
    final finalUri = (!isProxyRequest &&
            response.realUri.hasScheme &&
            response.realUri.host.isNotEmpty)
        ? response.realUri
        : initialUri;
    if (!isProxyRequest) {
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
        'The page exceeds the 2 MB import limit.',
      );
    }

    return (
      bodyText: data,
      finalUri: finalUri,
      isPlainText: isPlainText,
    );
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
