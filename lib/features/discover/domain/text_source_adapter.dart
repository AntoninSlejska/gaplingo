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
  });

  final String sourceId;
  final String sourceName;
  final String sourceUrl;
  final String languageCode;
  final String title;
  final String body;
  final String license;
  final String? author;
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
  });

  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
  });

  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview);

  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  });
}
