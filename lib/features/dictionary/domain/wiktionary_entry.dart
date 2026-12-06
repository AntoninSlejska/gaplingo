class WiktionaryTextSegment {
  const WiktionaryTextSegment({
    required this.text,
    this.linkWord,
    this.linkLanguageCode,
  });

  final String text;
  final String? linkWord;
  final String? linkLanguageCode;

  bool get isLink => linkWord != null && linkWord!.isNotEmpty;
}

class WiktionaryDefinition {
  const WiktionaryDefinition({
    required this.text,
    this.segments = const [],
    this.examples = const [],
  });

  final String text;
  final List<WiktionaryTextSegment> segments;
  final List<String> examples;
}

class WiktionarySection {
  const WiktionarySection({
    required this.partOfSpeech,
    this.ipa,
    required this.definitions,
  });

  final String partOfSpeech;
  final String? ipa;
  final List<WiktionaryDefinition> definitions;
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
