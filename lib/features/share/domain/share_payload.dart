import 'dart:convert';

import 'package:archive/archive.dart';

import '../../../domain/models/exercise_config.dart';

/// Optional exercise configuration included with a shared text or collection.
class SharedExerciseConfig {
  const SharedExerciseConfig({
    this.exerciseType,
    this.inputMode,
    this.density,
    this.paragraphsPerPart,
    this.instantFeedback,
    this.caseSensitive,
    this.partIndex,
  });

  final String? exerciseType;
  final String? inputMode;
  final String? density;
  final int? paragraphsPerPart;
  final bool? instantFeedback;
  final bool? caseSensitive;
  final int? partIndex;

  bool get isEmpty =>
      exerciseType == null &&
      inputMode == null &&
      density == null &&
      paragraphsPerPart == null &&
      instantFeedback == null &&
      caseSensitive == null &&
      partIndex == null;

  Map<String, dynamic> toJson() {
    return {
      if (exerciseType != null) 'exerciseType': exerciseType,
      if (inputMode != null) 'inputMode': inputMode,
      if (density != null) 'density': density,
      if (paragraphsPerPart != null) 'paragraphsPerPart': paragraphsPerPart,
      if (instantFeedback != null) 'instantFeedback': instantFeedback,
      if (caseSensitive != null) 'caseSensitive': caseSensitive,
      if (partIndex != null) 'partIndex': partIndex,
    };
  }

  factory SharedExerciseConfig.fromJson(Map<String, dynamic> json) {
    return SharedExerciseConfig(
      exerciseType: _nonEmptyString(json['exerciseType']),
      inputMode: _nonEmptyString(json['inputMode']),
      density: _nonEmptyString(json['density']),
      paragraphsPerPart: json['paragraphsPerPart'] is int
          ? json['paragraphsPerPart'] as int
          : null,
      instantFeedback: json['instantFeedback'] is bool
          ? json['instantFeedback'] as bool
          : null,
      caseSensitive:
          json['caseSensitive'] is bool ? json['caseSensitive'] as bool : null,
      partIndex: json['partIndex'] is int ? json['partIndex'] as int : null,
    );
  }

  ExerciseConfig toExerciseConfig(ExerciseConfig fallback) {
    return ExerciseConfig(
      type: exerciseType != null
          ? ExerciseType.fromName(exerciseType)
          : fallback.type,
      inputMode: inputMode != null
          ? ClozeInputMode.fromName(inputMode)
          : fallback.inputMode,
      density:
          density != null ? GapDensity.fromName(density) : fallback.density,
      instantFeedback: instantFeedback ?? fallback.instantFeedback,
      caseSensitive: caseSensitive ?? fallback.caseSensitive,
      partIndex: partIndex ?? fallback.partIndex,
    );
  }
}

/// Payload for a single shared text and its exercise configuration.
class SharedExercisePayload {
  const SharedExercisePayload({
    required this.languageCode,
    required this.title,
    required this.body,
    this.cefrLevel,
    this.author,
    this.license,
    this.sourceName,
    this.sourceUrl,
    this.config,
  });

  static const int currentVersion = 1;
  static const String payloadKind = 'exercise';

  final String languageCode;
  final String title;
  final String body;
  final String? cefrLevel;
  final String? author;
  final String? license;
  final String? sourceName;
  final String? sourceUrl;
  final SharedExerciseConfig? config;

  Map<String, dynamic> toJson() {
    return {
      'v': currentVersion,
      'kind': payloadKind,
      'languageCode': languageCode,
      'title': title,
      'body': body,
      if (cefrLevel != null) 'cefrLevel': cefrLevel,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (sourceName != null) 'sourceName': sourceName,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (config != null && !config!.isEmpty) 'config': config!.toJson(),
    };
  }

  factory SharedExercisePayload.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'];
    if (kind != null && kind != payloadKind) {
      throw const FormatException('Invalid shared exercise payload kind.');
    }
    final languageCode = _validLanguageCode(json['languageCode']);
    final title = _nonEmptyString(json['title']);
    final body = _nonEmptyString(json['body']);
    if (languageCode == null || title == null || body == null) {
      throw const FormatException('Missing or invalid shared exercise fields.');
    }

    final rawConfig = json['config'];
    return SharedExercisePayload(
      languageCode: languageCode,
      title: title,
      body: body,
      cefrLevel: _nonEmptyString(json['cefrLevel']),
      author: _nonEmptyString(json['author']),
      license: _nonEmptyString(json['license']),
      sourceName: _nonEmptyString(json['sourceName']),
      sourceUrl: _nonEmptyString(json['sourceUrl']),
      config: rawConfig is Map<String, dynamic>
          ? SharedExerciseConfig.fromJson(rawConfig)
          : null,
    );
  }
}

/// A single chapter or text entry inside a shared collection.
class SharedCollectionItem {
  const SharedCollectionItem({
    required this.chapterOrder,
    required this.title,
    this.body,
    this.cefrLevel,
    this.author,
    this.license,
    this.sourceName,
    this.sourceUrl,
    this.config,
  });

  final int chapterOrder;
  final String title;
  final String? body;
  final String? cefrLevel;
  final String? author;
  final String? license;
  final String? sourceName;
  final String? sourceUrl;
  final SharedExerciseConfig? config;

  bool get hasBody => body != null && body!.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'chapterOrder': chapterOrder,
      'title': title,
      if (body != null) 'body': body,
      if (cefrLevel != null) 'cefrLevel': cefrLevel,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (sourceName != null) 'sourceName': sourceName,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (config != null && !config!.isEmpty) 'config': config!.toJson(),
    };
  }

  factory SharedCollectionItem.fromJson(Map<String, dynamic> json) {
    final title = _nonEmptyString(json['title']);
    if (title == null) {
      throw const FormatException('Missing chapter title in shared collection.');
    }
    final rawConfig = json['config'];
    return SharedCollectionItem(
      chapterOrder:
          json['chapterOrder'] is int ? json['chapterOrder'] as int : 0,
      title: title,
      body: _nonEmptyString(json['body']),
      cefrLevel: _nonEmptyString(json['cefrLevel']),
      author: _nonEmptyString(json['author']),
      license: _nonEmptyString(json['license']),
      sourceName: _nonEmptyString(json['sourceName']),
      sourceUrl: _nonEmptyString(json['sourceUrl']),
      config: rawConfig is Map<String, dynamic>
          ? SharedExerciseConfig.fromJson(rawConfig)
          : null,
    );
  }
}

/// Payload for a shared collection of texts and exercise configurations.
class SharedCollectionPayload {
  const SharedCollectionPayload({
    required this.languageCode,
    required this.title,
    this.description,
    this.author,
    this.license,
    this.sourceName,
    this.sourceUrl,
    this.config,
    required this.items,
  });

  static const int currentVersion = 1;
  static const String payloadKind = 'collection';

  final String languageCode;
  final String title;
  final String? description;
  final String? author;
  final String? license;
  final String? sourceName;
  final String? sourceUrl;
  final SharedExerciseConfig? config;
  final List<SharedCollectionItem> items;

  Map<String, dynamic> toJson() {
    return {
      'v': currentVersion,
      'kind': payloadKind,
      'languageCode': languageCode,
      'title': title,
      if (description != null) 'description': description,
      if (author != null) 'author': author,
      if (license != null) 'license': license,
      if (sourceName != null) 'sourceName': sourceName,
      if (sourceUrl != null) 'sourceUrl': sourceUrl,
      if (config != null && !config!.isEmpty) 'config': config!.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory SharedCollectionPayload.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'];
    if (kind != null && kind != payloadKind) {
      throw const FormatException('Invalid shared collection payload kind.');
    }
    final languageCode = _validLanguageCode(json['languageCode']);
    final title = _nonEmptyString(json['title']);
    final rawItems = json['items'];
    if (languageCode == null || title == null || rawItems is! List) {
      throw const FormatException('Missing or invalid shared collection fields.');
    }
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(SharedCollectionItem.fromJson)
        .toList();
    if (items.isEmpty) {
      throw const FormatException('Shared collection contains no items.');
    }

    final rawConfig = json['config'];
    return SharedCollectionPayload(
      languageCode: languageCode,
      title: title,
      description: _nonEmptyString(json['description']),
      author: _nonEmptyString(json['author']),
      license: _nonEmptyString(json['license']),
      sourceName: _nonEmptyString(json['sourceName']),
      sourceUrl: _nonEmptyString(json['sourceUrl']),
      config: rawConfig is Map<String, dynamic>
          ? SharedExerciseConfig.fromJson(rawConfig)
          : null,
      items: items,
    );
  }
}

enum ShareReferenceKind {
  exerciseData,
  gistId,
  rawJson,
}

class ShareReference {
  const ShareReference._(this.kind, this.value);

  const ShareReference.exerciseData(String data)
      : this._(ShareReferenceKind.exerciseData, data);

  const ShareReference.gistId(String id)
      : this._(ShareReferenceKind.gistId, id);

  const ShareReference.rawJson(String json)
      : this._(ShareReferenceKind.rawJson, json);

  final ShareReferenceKind kind;
  final String value;
}

/// Encodes/decodes compressed URL-hash payloads and parses share links.
class ShareCodec {
  ShareCodec._();

  static const String defaultWebBaseUrl = 'https://www.slejska.eu/gaplingo/';
  static const int maxRecommendedUrlLength = 4096;
  static const int maxEncodedExerciseChars = 65536;
  static const int maxDecodedExerciseBytes = 256 * 1024;
  static const int maxCollectionJsonBytes = 5 * 1024 * 1024;

  static final RegExp _gistIdPattern = RegExp(r'^[a-fA-F0-9]{20,40}$');
  static final RegExp _languageCodePattern =
      RegExp(r'^[a-z]{2,3}(?:-[a-z0-9]{2,6})?$');

  static bool isValidGistId(String id) => _gistIdPattern.hasMatch(id.trim());

  static String? normalizeLanguageCode(String? value) =>
      _validLanguageCode(value);

  static String encodeExercise(SharedExercisePayload payload) {
    final jsonBytes = utf8.encode(jsonEncode(payload.toJson()));
    final gzipped = const GZipEncoder().encode(jsonBytes);
    return base64Url.encode(gzipped).replaceAll('=', '');
  }

  static SharedExercisePayload decodeExercise(String encoded) {
    final clean = encoded.trim();
    if (clean.isEmpty) {
      throw const FormatException('Empty share payload.');
    }
    if (clean.length > maxEncodedExerciseChars) {
      throw const FormatException('Shared exercise payload is too large.');
    }
    try {
      final normalized = base64Url.normalize(clean);
      final compressed = base64Url.decode(normalized);
      final jsonBytes = _decodeGzipWithLimit(
        compressed,
        maxBytes: maxDecodedExerciseBytes,
      );
      final decoded = jsonDecode(utf8.decode(jsonBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object.');
      }
      return SharedExercisePayload.fromJson(decoded);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Could not decode shared exercise data.');
    }
  }

  static List<int> _decodeGzipWithLimit(
    List<int> compressed, {
    required int maxBytes,
  }) {
    final input = InputMemoryStream(compressed);
    final output = OutputMemoryStream();
    try {
      const GZipDecoder().decodeStream(input, output);
      final bytes = output.getBytes();
      if (bytes.length > maxBytes) {
        throw const FormatException('Decompressed exercise payload is too large.');
      }
      return bytes;
    } finally {
      input.close();
      output.close();
    }
  }

  static String buildExerciseShareUrl(
    SharedExercisePayload payload, {
    String baseUrl = defaultWebBaseUrl,
  }) {
    final encoded = encodeExercise(payload);
    final normalizedBase = _normalizeBaseUrl(baseUrl);
    return '$normalizedBase#/share?d=$encoded';
  }

  static String buildGistShareUrl(
    String gistId, {
    String baseUrl = defaultWebBaseUrl,
  }) {
    final normalizedBase = _normalizeBaseUrl(baseUrl);
    return '$normalizedBase#/share?gist=${Uri.encodeQueryComponent(gistId.trim())}';
  }

  static ShareReference? parseShareInput(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('{')) {
      if (trimmed.length > maxCollectionJsonBytes) return null;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          return ShareReference.rawJson(trimmed);
        }
      } on FormatException {
        return null;
      }
      return null;
    }

    if (isValidGistId(trimmed)) {
      return ShareReference.gistId(trimmed);
    }

    // Check host-anchored Gist URLs and query parameters in URI or fragment.
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      final host = uri.host.toLowerCase();
      if (uri.scheme == 'https' &&
          (host == 'gist.github.com' || host == 'gist.githubusercontent.com')) {
        for (final segment in uri.pathSegments) {
          if (isValidGistId(segment)) {
            return ShareReference.gistId(segment);
          }
        }
        return null;
      }
      if (uri.scheme == 'https' &&
          host == 'api.github.com' &&
          uri.pathSegments.length >= 2 &&
          uri.pathSegments[0] == 'gists' &&
          isValidGistId(uri.pathSegments[1])) {
        return ShareReference.gistId(uri.pathSegments[1]);
      }

      final fromQuery = _extractFromQueryParams(uri.queryParameters);
      if (fromQuery != null) return fromQuery;

      if (uri.fragment.isNotEmpty) {
        final fragUri = Uri.tryParse(
          uri.fragment.startsWith('/') ? uri.fragment : '/${uri.fragment}',
        );
        if (fragUri != null) {
          final fromFrag = _extractFromQueryParams(fragUri.queryParameters);
          if (fromFrag != null) return fromFrag;
        }
      }
    }

    // Fallback: treat as raw compressed exercise token if it decodes cleanly.
    try {
      decodeExercise(trimmed);
      return ShareReference.exerciseData(trimmed);
    } on FormatException {
      return null;
    }
  }

  static ShareReference? _extractFromQueryParams(Map<String, String> params) {
    final data = params['d'];
    if (data != null && data.trim().isNotEmpty) {
      final cleanData = data.trim();
      if (cleanData.length <= maxEncodedExerciseChars) {
        return ShareReference.exerciseData(cleanData);
      }
      return null;
    }
    final gist = params['gist'];
    if (gist != null && isValidGistId(gist)) {
      return ShareReference.gistId(gist.trim());
    }
    return null;
  }

  static String _normalizeBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.endsWith('/')) return trimmed;
    return '$trimmed/';
  }
}

String? _validLanguageCode(dynamic value) {
  final raw = _nonEmptyString(value);
  if (raw == null) return null;
  final normalized = raw.toLowerCase();
  if (normalized.length < 2 || normalized.length > 10) return null;
  if (!ShareCodec._languageCodePattern.hasMatch(normalized)) return null;
  return normalized;
}

String? _nonEmptyString(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
