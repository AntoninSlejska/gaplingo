import 'package:dio/dio.dart';

import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'text_cleaner.dart';

class GlobalVoicesSourceAdapter implements TextSourceAdapter {
  GlobalVoicesSourceAdapter({
    required this.config,
    required this.languageCode,
    required this.dio,
  });

  final LanguageSourceConfig config;
  final String languageCode;
  final Dio dio;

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
    int page = 1,
  }) async {
    try {
      final response = await dio.get<List<dynamic>>(
        _endpoint,
        queryParameters: {
          'per_page': '${limit.clamp(1, 20)}',
          if (page > 1) 'page': '$page',
          '_fields': 'id,link,title,excerpt,content',
        },
      );
      return _parsePosts(response.data, languageCode: languageCode);
    } on DioException catch (e) {
      if (page > 1 && e.response?.statusCode == 400) {
        return const [];
      }
      rethrow;
    }
  }

  @override
  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
    int page = 1,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return fetchLatest(languageCode: languageCode, limit: limit, page: page);
    }

    try {
      final response = await dio.get<List<dynamic>>(
        _endpoint,
        queryParameters: {
          'search': trimmed,
          'per_page': '${limit.clamp(1, 20)}',
          if (page > 1) 'page': '$page',
          '_fields': 'id,link,title,excerpt,content',
        },
      );
      return _parsePosts(response.data, languageCode: languageCode);
    } on DioException catch (e) {
      if (page > 1 && e.response?.statusCode == 400) {
        return const [];
      }
      rethrow;
    }
  }

  @override
  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview) async {
    if (preview.preloadedFullBody != null &&
        preview.preloadedFullBody!.trim().isNotEmpty) {
      return RemoteTextFull(
        sourceId: id,
        sourceName: displayName,
        sourceUrl: preview.sourceUrl,
        languageCode: preview.languageCode,
        title: preview.title,
        body: preview.preloadedFullBody!,
        license: licenseName,
        author: preview.author,
      );
    }

    if (preview.remoteId != null && preview.remoteId!.isNotEmpty) {
      final response = await dio.get<Map<String, dynamic>>(
        '$_endpoint/${preview.remoteId}',
        queryParameters: {'_fields': 'id,link,title,content'},
      );
      final post = response.data;
      if (post != null) {
        final contentHtml =
            (post['content'] as Map<String, dynamic>?)?['rendered'] as String? ??
                '';
        final cleaned = TextCleaner.cleanHtmlToPlainText(contentHtml);
        if (cleaned.isNotEmpty) {
          return RemoteTextFull(
            sourceId: id,
            sourceName: displayName,
            sourceUrl: (post['link'] as String?) ?? preview.sourceUrl,
            languageCode: preview.languageCode,
            title: preview.title,
            body: cleaned,
            license: licenseName,
            author: preview.author,
          );
        }
      }
    }

    return RemoteTextFull(
      sourceId: id,
      sourceName: displayName,
      sourceUrl: preview.sourceUrl,
      languageCode: preview.languageCode,
      title: preview.title,
      body: preview.excerpt,
      license: licenseName,
      author: preview.author,
    );
  }

  @override
  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  }) async {
    final uri = Uri.tryParse(sourceUrl);
    final slug = uri?.pathSegments.lastWhere(
          (s) => s.isNotEmpty,
          orElse: () => '',
        ) ??
        '';
    final response = await dio.get<List<dynamic>>(
      _endpoint,
      queryParameters: {
        if (slug.isNotEmpty) 'slug': slug,
        '_fields': 'id,link,title,excerpt,content',
      },
    );
    final posts = _parsePosts(response.data, languageCode: languageCode);
    if (posts.isEmpty) {
      throw StateError('Post not found for $sourceUrl');
    }
    return fetchFull(posts.first);
  }

  List<RemoteTextPreview> _parsePosts(
    List<dynamic>? rawList, {
    required String languageCode,
  }) {
    if (rawList == null || rawList.isEmpty) return const [];

    final results = <RemoteTextPreview>[];
    for (final item in rawList) {
      final post = item as Map<String, dynamic>;
      final titleHtml =
          (post['title'] as Map<String, dynamic>?)?['rendered'] as String? ?? '';
      final excerptHtml =
          (post['excerpt'] as Map<String, dynamic>?)?['rendered'] as String? ?? '';
      final contentHtml =
          (post['content'] as Map<String, dynamic>?)?['rendered'] as String? ?? '';

      final title = TextCleaner.cleanHtmlToPlainText(titleHtml);
      final excerpt = TextCleaner.cleanHtmlToPlainText(excerptHtml);
      final fullBody = TextCleaner.cleanHtmlToPlainText(contentHtml);
      final link = post['link'] as String? ?? '';

      if (title.isEmpty || link.isEmpty || (fullBody.length < 80 && excerpt.length < 80)) {
        continue;
      }

      results.add(
        RemoteTextPreview(
          sourceId: id,
          sourceName: displayName,
          sourceUrl: link,
          languageCode: languageCode,
          title: title,
          excerpt: excerpt.isNotEmpty ? excerpt : fullBody,
          license: licenseName,
          author: 'Global Voices',
          remoteId: post['id']?.toString(),
          preloadedFullBody: fullBody.isNotEmpty ? fullBody : null,
        ),
      );
    }
    return results;
  }
}
