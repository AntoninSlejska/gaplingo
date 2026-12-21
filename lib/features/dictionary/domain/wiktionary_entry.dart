import 'dart:convert';

class WiktionaryTextSegment {
  const WiktionaryTextSegment({
    required this.text,
    this.linkWord,
    this.linkLanguageCode,
  });

  factory WiktionaryTextSegment.fromJson(Map<String, dynamic> json) {
    return WiktionaryTextSegment(
      text: (json['text'] ?? '').toString(),
      linkWord: json['linkWord'] as String?,
      linkLanguageCode: json['linkLanguageCode'] as String?,
    );
  }

  final String text;
  final String? linkWord;
  final String? linkLanguageCode;

  bool get isLink => linkWord != null && linkWord!.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'text': text,
        if (linkWord != null) 'linkWord': linkWord,
        if (linkLanguageCode != null) 'linkLanguageCode': linkLanguageCode,
      };
}

class WiktionaryDefinition {
  const WiktionaryDefinition({
    required this.text,
    this.segments = const [],
    this.examples = const [],
  });

  factory WiktionaryDefinition.fromJson(Map<String, dynamic> json) {
    final rawSegments = json['segments'];
    final segments = rawSegments is List
        ? rawSegments
            .whereType<Map>()
            .map((m) => WiktionaryTextSegment.fromJson(
                  Map<String, dynamic>.from(m),
                ))
            .toList()
        : const <WiktionaryTextSegment>[];
    final rawExamples = json['examples'];
    final examples = rawExamples is List
        ? rawExamples.map((e) => e.toString()).toList()
        : const <String>[];
    return WiktionaryDefinition(
      text: (json['text'] ?? '').toString(),
      segments: segments,
      examples: examples,
    );
  }

  final String text;
  final List<WiktionaryTextSegment> segments;
  final List<String> examples;

  Map<String, dynamic> toJson() => {
        'text': text,
        if (segments.isNotEmpty)
          'segments': segments.map((s) => s.toJson()).toList(),
        if (examples.isNotEmpty) 'examples': examples,
      };
}

class WiktionarySection {
  const WiktionarySection({
    required this.partOfSpeech,
    this.ipa,
    required this.definitions,
  });

  factory WiktionarySection.fromJson(Map<String, dynamic> json) {
    final rawDefs = json['definitions'];
    final definitions = rawDefs is List
        ? rawDefs
            .whereType<Map>()
            .map((m) => WiktionaryDefinition.fromJson(
                  Map<String, dynamic>.from(m),
                ))
            .toList()
        : const <WiktionaryDefinition>[];
    return WiktionarySection(
      partOfSpeech: (json['partOfSpeech'] ?? '').toString(),
      ipa: json['ipa'] as String?,
      definitions: definitions,
    );
  }

  final String partOfSpeech;
  final String? ipa;
  final List<WiktionaryDefinition> definitions;

  Map<String, dynamic> toJson() => {
        'partOfSpeech': partOfSpeech,
        if (ipa != null) 'ipa': ipa,
        'definitions': definitions.map((d) => d.toJson()).toList(),
      };
}

class WiktionaryEntry {
  const WiktionaryEntry({
    required this.headword,
    required this.languageCode,
    required this.wiktionaryEdition,
    required this.sourceUrl,
    required this.sections,
    this.audioUrls = const [],
  });

  final String headword;
  final String languageCode;
  final String wiktionaryEdition;
  final String sourceUrl;
  final List<WiktionarySection> sections;
  final List<String> audioUrls;

  bool get hasAudio => audioUrls.isNotEmpty;

  String? get primaryPartOfSpeech {
    for (final section in sections) {
      final pos = section.partOfSpeech.trim();
      if (pos.isNotEmpty) return pos;
    }
    return null;
  }

  String? get primaryIpa {
    for (final section in sections) {
      final ipa = section.ipa?.trim();
      if (ipa != null && ipa.isNotEmpty) return ipa;
    }
    return null;
  }

  String get primaryDefinitionText {
    for (final section in sections) {
      for (final def in section.definitions) {
        final text = def.text.trim();
        if (text.isNotEmpty) return text;
      }
    }
    return headword;
  }

  String? get primaryExample {
    for (final section in sections) {
      for (final def in section.definitions) {
        for (final example in def.examples) {
          final text = example.trim();
          if (text.isNotEmpty) return text;
        }
      }
    }
    return null;
  }

  static String encodeSections(List<WiktionarySection> sections) {
    return jsonEncode(sections.map((s) => s.toJson()).toList());
  }

  static List<WiktionarySection> decodeSections(String rawJson) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => WiktionarySection.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String? sanitizeExternalHttpUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    return uri.toString();
  }

  static String encodeAudioUrls(List<String> urls) {
    final cleaned = urls
        .map(sanitizeExternalHttpUrl)
        .whereType<String>()
        .toList();
    return jsonEncode(cleaned);
  }

  static List<String> decodeAudioUrls(String rawJson) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      return decoded
          .whereType<String>()
          .map(sanitizeExternalHttpUrl)
          .whereType<String>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  WiktionaryEntry copyWith({List<String>? audioUrls}) {
    return WiktionaryEntry(
      headword: headword,
      languageCode: languageCode,
      wiktionaryEdition: wiktionaryEdition,
      sourceUrl: sourceUrl,
      sections: sections,
      audioUrls: audioUrls ?? this.audioUrls,
    );
  }
}
