import '../../../domain/nlp/unicode_tokenizer.dart';

class RemoteChapterRef {
  const RemoteChapterRef({
    required this.order,
    required this.title,
    required this.sourceUrl,
  });

  final int order;
  final String title;
  final String sourceUrl;
}

class RemoteTextPreview {
  const RemoteTextPreview({
    required this.sourceId,
    required this.sourceName,
    required this.sourceUrl,
    required this.languageCode,
    required this.title,
    required this.excerpt,
    required this.license,
    this.author,
    this.remoteId,
    this.preloadedFullBody,
    this.isCollection = false,
    this.estimatedChapterCount,
  });

  final String sourceId;
  final String sourceName;
  final String sourceUrl;
  final String languageCode;
  final String title;
  final String excerpt;
  final String license;
  final String? author;
  final String? remoteId;
  final String? preloadedFullBody;
  final bool isCollection;
  final int? estimatedChapterCount;
}

class RemoteTextFull {
  const RemoteTextFull({
    required this.sourceId,
    required this.sourceName,
    required this.sourceUrl,
    required this.languageCode,
    required this.title,
    required this.body,
    required this.license,
    this.author,
    this.chapters = const [],
  });

  final String sourceId;
  final String sourceName;
  final String sourceUrl;
  final String languageCode;
  final String title;
  final String body;
  final String license;
  final String? author;
  final List<RemoteChapterRef> chapters;

  bool get hasChapters => chapters.length >= 2;

  bool get isCollectionOnly =>
      hasChapters && UnicodeTokenizer.countWords(body) < 60;
}

/// Pluggable interface for live open-licensed text providers
/// (Klexikon, Simple English Wikipedia, Wikipedia, Wikisource, Global Voices).
abstract class TextSourceAdapter {
  String get id;
  String get displayName;
  List<String> get supportedLanguages;
  String get licenseName;

  Future<List<RemoteTextPreview>> fetchLatest({
    required String languageCode,
    int limit = 20,
    int page = 1,
  });

  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
    int page = 1,
  });

  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview);

  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  });
}
