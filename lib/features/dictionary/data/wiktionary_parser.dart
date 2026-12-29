import 'package:html/parser.dart' as html_parser;

import '../domain/wiktionary_entry.dart';

class WiktionaryParser {
  static final RegExp _scriptStyleRegex = RegExp(
    r'<(script|style)\b[^>]*>[\s\S]*?</\1>',
    caseSensitive: false,
  );
  static final RegExp _htmlCommentRegex = RegExp(r'<!--[\s\S]*?-->');
  static final RegExp _tagRegex = RegExp(r'<[^>]+>');
  static final RegExp _decimalEntityRegex = RegExp(r'&#(\d+);');
  static final RegExp _hexEntityRegex = RegExp(r'&#x([0-9a-fA-F]+);');
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  static final RegExp _anchorRegex = RegExp(
    r'<a\b([^>]*)>([\s\S]*?)</a>',
    caseSensitive: false,
  );
  static final RegExp _hrefAttrRegex = RegExp(
    r'''href\s*=\s*(?:"([^"]*)"|'([^']*)')''',
    caseSensitive: false,
  );
  static final RegExp _classAttrRegex = RegExp(
    r'''class\s*=\s*(?:"([^"]*)"|'([^']*)')''',
    caseSensitive: false,
  );
  static final RegExp _redlinkClassRegex = RegExp(r'(?:^|\s)new(?:\s|$)');

  static final RegExp _l2HeadingRegex = RegExp(
    r'^==\s*([^=\n]+?)\s*==\s*$',
    multiLine: true,
  );
  static final RegExp _l3HeadingRegex = RegExp(
    r'^===\s*([^=\n]+?)\s*===\s*$',
    multiLine: true,
  );
  static final RegExp _h2HtmlRegex = RegExp(
    r'<h2\b[^>]*>([\s\S]*?)</h2>',
    caseSensitive: false,
  );
  static final RegExp _h3HtmlRegex = RegExp(
    r'<h3\b[^>]*>([\s\S]*?)</h3>',
    caseSensitive: false,
  );
  static final RegExp _h4HtmlRegex = RegExp(
    r'<h4\b[^>]*>([\s\S]*?)</h4>',
    caseSensitive: false,
  );
  static final RegExp _pHtmlRegex = RegExp(
    r'<p\b[^>]*>([\s\S]*?)</p>',
    caseSensitive: false,
  );
  static final RegExp _ddHtmlRegex = RegExp(
    r'<dd\b[^>]*>([\s\S]*?)</dd>',
    caseSensitive: false,
  );
  static final RegExp _liHtmlRegex = RegExp(
    r'<li\b[^>]*>([\s\S]*?)</li>',
    caseSensitive: false,
  );
  static final RegExp _ipaSpanHtmlRegex = RegExp(
    r'<span\b[^>]*class\s*=\s*["\x27][^"\x27]*\bipa\b[^"\x27]*["\x27][^>]*>([\s\S]*?)</span>',
    caseSensitive: false,
  );
  static final RegExp _ipaDdHtmlRegex = RegExp(
    r'<dd\b[^>]*>\s*(?:<[^>]+>\s*)*IPA:\s*([\s\S]*?)</dd>',
    caseSensitive: false,
  );
  static final RegExp _ipaPlainRegex = RegExp(r'\bIPA:\s*([^\n<]+)');
  static final RegExp _wikimediaAudioUrlRegex = RegExp(
    r'(?:https?:)?//upload\.wikimedia\.org/[^\s"\x27<>\\]+\.(?:mp3|ogg|oga|wav|m4a|opus)(?:\?[^\s"\x27<>\\]*)?',
    caseSensitive: false,
  );
  static final RegExp _audioExtensionRegex = RegExp(
    r'\.(?:mp3|ogg|oga|wav|m4a|opus)$',
    caseSensitive: false,
  );
  static final RegExp _commonsOriginalAudioRegex = RegExp(
    r'^(https://upload\.wikimedia\.org/wikipedia/commons)/(?!transcoded/)([0-9a-f]/[0-9a-f]{2}/([^/]+))$',
    caseSensitive: false,
  );
  static final RegExp _audioTagRegex = RegExp(
    r'<audio\b[^>]*>[\s\S]*?</audio>',
    caseSensitive: false,
  );
  static final RegExp _sourceSrcAttrRegex = RegExp(
    r'''<source\b[^>]*\bsrc\s*=\s*(?:"([^"]*)"|'([^']*)')''',
    caseSensitive: false,
  );
  static final RegExp _hoerbeispieleBlockRegex = RegExp(
    r'Hörbeispiele:[\s\S]*?</dl>',
    caseSensitive: false,
  );
  static final RegExp _bedeutungenOrBeispieleRegex = RegExp(
    r'(?:Bedeutungen:|Beispiele:)',
    caseSensitive: false,
  );
  static final RegExp _editBracketRegex = RegExp(
    r'\s*\[(?:Bearbeiten|edit|editovat|modifier(?:\s*\|\s*modifier le (?:wikicode|code))?|modifier le (?:wikicode|code))\]\s*$',
    caseSensitive: false,
  );
  static final RegExp _senseMarkerRegex = RegExp(r'^\[[0-9a-zA-Z.,\s-]+\]\s*');
  static final RegExp _deSubsectionHeaderRegex = RegExp(
    r'^[A-Za-zÄÖÜäöüß][A-Za-zÄÖÜäöüß -]{1,40}:\s*$',
  );

  static const Map<String, String> _namedEntities = {
    '&nbsp;': ' ',
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
    '&ndash;': '–',
    '&mdash;': '—',
    '&hellip;': '…',
  };

  /// Strips HTML markup/comments/styles/scripts from Wiktionary snippets
  /// and normalizes entities and whitespace into readable plain text.
  static String cleanDefinitionHtml(String html) {
    return _cleanHtmlPreservingBoundarySpaces(html).trim();
  }

  static String _cleanHtmlPreservingBoundarySpaces(String html) {
    if (html.isEmpty) return '';
    var text = html
        .replaceAll(_scriptStyleRegex, ' ')
        .replaceAll(_htmlCommentRegex, ' ')
        .replaceAll(_tagRegex, '');

    text = _decodeEntities(text);
    return text.replaceAll(_whitespaceRegex, ' ');
  }

  static String _decodeEntities(String input) {
    var text = input;
    for (final entry in _namedEntities.entries) {
      text = text.replaceAll(entry.key, entry.value);
    }
    text = text.replaceAllMapped(_decimalEntityRegex, (m) {
      final code = int.tryParse(m.group(1)!);
      if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
      return String.fromCharCode(code);
    });
    text = text.replaceAllMapped(_hexEntityRegex, (m) {
      final code = int.tryParse(m.group(1)!, radix: 16);
      if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
      return String.fromCharCode(code);
    });
    return text;
  }

  /// Parses an HTML definition fragment into clickable word link segments and
  /// plain text segments while preserving inter-word spacing cleanly.
  static List<WiktionaryTextSegment> parseHtmlSegments(
    String html, {
    required String defaultLinkLanguageCode,
  }) {
    if (html.isEmpty) return const [];
    final sanitized = html
        .replaceAll(_scriptStyleRegex, ' ')
        .replaceAll(_htmlCommentRegex, ' ');

    final rawSegments = <WiktionaryTextSegment>[];
    var cursor = 0;

    for (final match in _anchorRegex.allMatches(sanitized)) {
      if (match.start > cursor) {
        final plain = _cleanHtmlPreservingBoundarySpaces(
          sanitized.substring(cursor, match.start),
        );
        if (plain.isNotEmpty) {
          rawSegments.add(WiktionaryTextSegment(text: plain));
        }
      }

      final attrs = match.group(1) ?? '';
      final innerHtml = match.group(2) ?? '';
      final label = cleanDefinitionHtml(innerHtml);
      if (label.isNotEmpty) {
        final linkTarget = _extractLinkTarget(
          attrs: attrs,
          defaultLinkLanguageCode: defaultLinkLanguageCode,
        );
        if (linkTarget != null) {
          rawSegments.add(
            WiktionaryTextSegment(
              text: label,
              linkWord: linkTarget.word,
              linkLanguageCode: linkTarget.languageCode,
            ),
          );
        } else {
          rawSegments.add(WiktionaryTextSegment(text: label));
        }
      }

      cursor = match.end;
    }

    if (cursor < sanitized.length) {
      final tail = _cleanHtmlPreservingBoundarySpaces(
        sanitized.substring(cursor),
      );
      if (tail.isNotEmpty) {
        rawSegments.add(WiktionaryTextSegment(text: tail));
      }
    }

    return _mergeAndTrimSegments(rawSegments);
  }

  static ({String word, String languageCode})? _extractLinkTarget({
    required String attrs,
    required String defaultLinkLanguageCode,
  }) {
    final classMatch = _classAttrRegex.firstMatch(attrs);
    final classAttr = (classMatch?.group(1) ?? classMatch?.group(2) ?? '').trim();
    if (_redlinkClassRegex.hasMatch(classAttr)) {
      return null;
    }

    final hrefMatch = _hrefAttrRegex.firstMatch(attrs);
    var href = (hrefMatch?.group(1) ?? hrefMatch?.group(2) ?? '').trim();
    if (href.isEmpty) return null;
    href = _decodeEntities(href);

    String pathAndFragment;
    if (href.startsWith('/wiki/')) {
      pathAndFragment = href.substring('/wiki/'.length);
    } else if (href.startsWith('./')) {
      pathAndFragment = href.substring('./'.length);
    } else {
      return null;
    }

    final hashIdx = pathAndFragment.indexOf('#');
    final rawPage =
        (hashIdx >= 0 ? pathAndFragment.substring(0, hashIdx) : pathAndFragment)
            .split('?')
            .first;
    final rawFragment =
        hashIdx >= 0 ? pathAndFragment.substring(hashIdx + 1) : null;

    if (rawPage.isEmpty) return null;

    String decodedWord;
    try {
      decodedWord = Uri.decodeComponent(rawPage).replaceAll('_', ' ').trim();
    } on ArgumentError {
      return null;
    }

    if (decodedWord.isEmpty || decodedWord.contains(':')) {
      return null;
    }

    var languageCode = defaultLinkLanguageCode;
    if (rawFragment != null && rawFragment.isNotEmpty) {
      try {
        final decodedFrag = rawFragment.contains('%')
            ? Uri.decodeComponent(rawFragment)
            : rawFragment;
        final frag = decodedFrag.toLowerCase();
        if (frag == 'en' ||
            frag.startsWith('english') ||
            frag.startsWith('englisch') ||
            frag.startsWith('angličtina') ||
            frag.startsWith('anglais')) {
          languageCode = 'en';
        } else if (frag == 'fr' ||
            frag.startsWith('french') ||
            frag.startsWith('französisch') ||
            frag.startsWith('francouzština') ||
            frag.startsWith('français')) {
          languageCode = 'fr';
        } else if (frag == 'de' ||
            frag.startsWith('german') ||
            frag.startsWith('deutsch') ||
            frag.startsWith('němčina') ||
            frag.startsWith('allemand')) {
          languageCode = 'de';
        } else if (frag == 'cs' ||
            frag.startsWith('czech') ||
            frag.startsWith('tschechisch') ||
            frag.startsWith('čeština') ||
            frag.startsWith('tchèque')) {
          languageCode = 'cs';
        }
      } on ArgumentError {
        // Keep default language code if fragment escape is invalid.
      }
    }

    return (word: decodedWord, languageCode: languageCode);
  }

  static List<WiktionaryTextSegment> _mergeAndTrimSegments(
    List<WiktionaryTextSegment> input,
  ) {
    final merged = <WiktionaryTextSegment>[];
    for (final seg in input) {
      if (seg.text.isEmpty) continue;
      if (!seg.isLink && merged.isNotEmpty && !merged.last.isLink) {
        final combined =
            (merged.last.text + seg.text).replaceAll(_whitespaceRegex, ' ');
        merged[merged.length - 1] = WiktionaryTextSegment(text: combined);
      } else {
        merged.add(seg);
      }
    }

    while (merged.isNotEmpty && !merged.first.isLink) {
      final trimmed = merged.first.text.trimLeft();
      if (trimmed.isEmpty) {
        merged.removeAt(0);
      } else {
        merged[0] = WiktionaryTextSegment(text: trimmed);
        break;
      }
    }

    while (merged.isNotEmpty && !merged.last.isLink) {
      final trimmed = merged.last.text.trimRight();
      if (trimmed.isEmpty) {
        merged.removeLast();
      } else {
        merged[merged.length - 1] = WiktionaryTextSegment(text: trimmed);
        break;
      }
    }

    return merged;
  }

  static List<WiktionaryTextSegment> _stripSensePrefix(
    List<WiktionaryTextSegment> segments,
  ) {
    if (segments.isEmpty) return segments;
    final copy = List<WiktionaryTextSegment>.from(segments);
    if (!copy.first.isLink) {
      final stripped = copy.first.text.replaceFirst(_senseMarkerRegex, '').trimLeft();
      if (stripped.isEmpty) {
        copy.removeAt(0);
      } else {
        copy[0] = WiktionaryTextSegment(text: stripped);
      }
    }
    return _mergeAndTrimSegments(copy);
  }

  /// Parses `https://en.wiktionary.org/api/rest_v1/page/definition/<word>` JSON.
  static WiktionaryEntry? parseEnRestResponse({
    required Map<String, dynamic> data,
    required String headword,
    required String textLanguageCode,
  }) {
    final targetLang = textLanguageCode.toLowerCase();
    var rawSections = data[targetLang];

    if (rawSections is! List || rawSections.isEmpty) {
      final expectedName = _enLanguageName(targetLang);
      final other = data['other'];
      if (expectedName != null && other is List) {
        rawSections = other.where((item) {
          if (item is! Map) return false;
          final lang = (item['language'] ?? '').toString().trim().toLowerCase();
          return lang == expectedName.toLowerCase();
        }).toList();
      }
    }

    if (rawSections is! List || rawSections.isEmpty) return null;

    final sections = <WiktionarySection>[];
    for (final rawSection in rawSections) {
      if (rawSection is! Map) continue;
      final posRaw = (rawSection['partOfSpeech'] ?? '').toString().trim();
      final pos = posRaw.isEmpty ? 'Entry' : posRaw;
      final rawDefs = rawSection['definitions'];
      if (rawDefs is! List) continue;

      final defs = <WiktionaryDefinition>[];
      for (final rawDef in rawDefs) {
        if (defs.length >= 6) break;
        if (rawDef is! Map) continue;

        final rawHtml = (rawDef['definition'] ?? '').toString();
        final segments = parseHtmlSegments(
          rawHtml,
          defaultLinkLanguageCode: 'en',
        );
        final defText = segments.map((s) => s.text).join().trim();
        if (defText.isEmpty) continue;

        final examples = _extractEnExamples(rawDef);
        defs.add(
          WiktionaryDefinition(
            text: defText,
            segments: segments,
            examples: examples,
          ),
        );
      }

      if (defs.isNotEmpty) {
        sections.add(
          WiktionarySection(partOfSpeech: pos, definitions: defs),
        );
      }
    }

    if (sections.isEmpty) return null;

    return WiktionaryEntry(
      headword: headword,
      languageCode: targetLang,
      wiktionaryEdition: 'en',
      sourceUrl:
          'https://en.wiktionary.org/wiki/${Uri.encodeComponent(headword)}',
      sections: sections,
    );
  }

  static List<String> _extractEnExamples(Map<dynamic, dynamic> rawDef) {
    final examples = <String>[];
    final parsedExamples = rawDef['parsedExamples'];
    if (parsedExamples is List) {
      for (final item in parsedExamples) {
        if (examples.length >= 2) break;
        if (item is! Map) continue;
        final ex = cleanDefinitionHtml((item['example'] ?? '').toString());
        if (ex.isEmpty) continue;
        final tr = cleanDefinitionHtml((item['translation'] ?? '').toString());
        examples.add(tr.isNotEmpty ? '$ex — $tr' : ex);
      }
      if (examples.isNotEmpty) return examples;
    }

    final rawExamples = rawDef['examples'];
    if (rawExamples is List) {
      for (final item in rawExamples) {
        if (examples.length >= 2) break;
        final cleaned = cleanDefinitionHtml(item.toString());
        if (cleaned.isNotEmpty) examples.add(cleaned);
      }
    }
    return examples;
  }

  static String? _enLanguageName(String code) {
    return switch (code) {
      'en' => 'English',
      'fr' => 'French',
      'de' => 'German',
      'cs' => 'Czech',
      _ => null,
    };
  }

  /// Parses `https://de.wiktionary.org/w/api.php?action=parse&prop=text...` JSON
  /// including clickable internal word links.
  static WiktionaryEntry? parseDeParseResponse({
    required Map<String, dynamic> data,
    required String headword,
    required String textLanguageCode,
  }) {
    if (data['error'] != null) return null;
    final parse = data['parse'];
    if (parse is! Map) return null;
    final html = parse['text'];
    if (html is! String || html.trim().isEmpty) return null;

    final pageTitle = (parse['title'] ?? headword).toString().trim();
    final targetLang = textLanguageCode.toLowerCase();
    final langLabel = _deLanguageLabel(targetLang);
    if (langLabel == null) return null;

    final languageHtml = _findDeLanguageBlockHtml(html, langLabel);
    if (languageHtml == null) return null;

    final posBlocks = _splitHeadings(languageHtml, _h3HtmlRegex);
    final sections = <WiktionarySection>[];

    for (final block in posBlocks) {
      final section = _parseDePosHtmlBlock(
        rawHeadingHtml: block.heading,
        contentHtml: block.body,
        textLanguageCode: targetLang,
      );
      if (section != null) {
        sections.add(section);
      }
    }

    if (sections.isEmpty) return null;

    final audioUrls = extractDeAudioUrls(languageHtml);

    return WiktionaryEntry(
      headword: pageTitle,
      languageCode: targetLang,
      wiktionaryEdition: 'de',
      sourceUrl:
          'https://de.wiktionary.org/wiki/${Uri.encodeComponent(pageTitle)}',
      sections: sections,
      audioUrls: audioUrls,
    );
  }

  /// Normalizes a Wiktionary/Wikimedia audio URL and builds playback candidates,
  /// placing Wikimedia MP3 transcodes first for universal Web/iOS/Android support.
  static List<String> buildAudioCandidates(String rawUrl) {
    var clean = rawUrl.trim();
    if (clean.isEmpty) return const [];
    clean = clean.split('#').first.split('?').first.trim();
    if (clean.startsWith('//')) {
      clean = 'https:$clean';
    }
    if (!clean.startsWith('https://') && !clean.startsWith('http://')) {
      return const [];
    }
    if (!_audioExtensionRegex.hasMatch(clean)) {
      return const [];
    }
    if (clean.toLowerCase().endsWith('.mp3')) {
      return [clean];
    }
    final match = _commonsOriginalAudioRegex.firstMatch(clean);
    if (match != null) {
      final base = match.group(1)!;
      final pathPart = match.group(2)!;
      final fileName = match.group(3)!;
      final mp3Url = '$base/transcoded/$pathPart/$fileName.mp3';
      return [mp3Url, clean];
    }
    return [clean];
  }

  /// Extracts pronunciation audio URLs from a German Wiktionary language block HTML.
  static List<String> extractDeAudioUrls(String languageHtml) {
    if (languageHtml.isEmpty) return const [];
    final results = <String>[];
    final seen = <String>{};
    var recordingCount = 0;

    void collectFromMatches(Iterable<Match> matches) {
      for (final match in matches) {
        if (recordingCount >= 2) break;
        final candidates = buildAudioCandidates(match.group(0)!);
        if (candidates.isEmpty) continue;
        recordingCount++;
        for (final candidate in candidates) {
          if (seen.add(candidate)) {
            results.add(candidate);
          }
        }
      }
    }

    final hbMatch = _hoerbeispieleBlockRegex.firstMatch(languageHtml);
    if (hbMatch != null) {
      collectFromMatches(_wikimediaAudioUrlRegex.allMatches(hbMatch.group(0)!));
    }

    if (results.isEmpty) {
      final cutoff = languageHtml.indexOf(_bedeutungenOrBeispieleRegex);
      final headerSlice =
          cutoff > 0 ? languageHtml.substring(0, cutoff) : languageHtml;
      collectFromMatches(_wikimediaAudioUrlRegex.allMatches(headerSlice));
    }

    return results;
  }

  /// Extracts pronunciation audio URLs from `en.wiktionary.org/w/api.php?action=parse&prop=text` JSON.
  static List<String> extractEnAudioUrls({
    required Map<String, dynamic> data,
    required String textLanguageCode,
  }) {
    if (data['error'] != null) return const [];
    final parse = data['parse'];
    if (parse is! Map) return const [];
    final html = parse['text'];
    if (html is! String || html.trim().isEmpty) return const [];

    final expectedLang = _enLanguageName(textLanguageCode.toLowerCase());
    if (expectedLang == null) return const [];

    final l2Blocks = _splitHeadings(html, _h2HtmlRegex);
    String? langHtml;
    for (final block in l2Blocks) {
      final heading = cleanDefinitionHtml(block.heading)
          .replaceFirst(_editBracketRegex, '')
          .trim()
          .toLowerCase();
      if (heading == expectedLang.toLowerCase()) {
        langHtml = block.body;
        break;
      }
    }
    if (langHtml == null || langHtml.isEmpty) return const [];

    final results = <String>[];
    final seen = <String>{};
    var recordingCount = 0;

    for (final audioMatch in _audioTagRegex.allMatches(langHtml)) {
      if (recordingCount >= 2) break;
      final tagHtml = audioMatch.group(0)!;
      final rawSources = <String>[];
      for (final srcMatch in _sourceSrcAttrRegex.allMatches(tagHtml)) {
        final raw = (srcMatch.group(1) ?? srcMatch.group(2) ?? '').trim();
        if (raw.isNotEmpty) rawSources.add(raw);
      }
      if (rawSources.isEmpty) {
        for (final urlMatch in _wikimediaAudioUrlRegex.allMatches(tagHtml)) {
          rawSources.add(urlMatch.group(0)!);
        }
      }
      if (rawSources.isEmpty) continue;

      rawSources.sort((a, b) {
        final aMp3 = a.toLowerCase().contains('.mp3') ? 0 : 1;
        final bMp3 = b.toLowerCase().contains('.mp3') ? 0 : 1;
        return aMp3.compareTo(bMp3);
      });

      var addedForTag = false;
      for (final src in rawSources) {
        for (final candidate in buildAudioCandidates(src)) {
          if (seen.add(candidate)) {
            results.add(candidate);
            addedForTag = true;
          }
        }
      }
      if (addedForTag) {
        recordingCount++;
      }
    }

    return results;
  }

  static String? _findDeLanguageBlockHtml(String html, String langLabel) {
    final l2Blocks = _splitHeadings(html, _h2HtmlRegex);
    final needle = '($langLabel)'.toLowerCase();
    for (final block in l2Blocks) {
      final headingText = cleanDefinitionHtml(block.heading).toLowerCase();
      if (headingText.contains(needle)) {
        return block.body;
      }
    }
    return null;
  }

  static WiktionarySection? _parseDePosHtmlBlock({
    required String rawHeadingHtml,
    required String contentHtml,
    required String textLanguageCode,
  }) {
    final cleanedPos = cleanDefinitionHtml(rawHeadingHtml)
        .replaceFirst(_editBracketRegex, '')
        .trim();
    final partOfSpeech = cleanedPos.isEmpty ? 'Eintrag' : cleanedPos;
    final ipa = _extractDeHtmlIpa(contentHtml);

    final pMatches = _pHtmlRegex.allMatches(contentHtml).toList();
    final bedeutungen = <List<WiktionaryTextSegment>>[];
    final merkmale = <List<WiktionaryTextSegment>>[];
    final beispiele = <String>[];

    for (var i = 0; i < pMatches.length; i++) {
      final headerText = cleanDefinitionHtml(pMatches[i].group(1)!).trim();
      final sliceStart = pMatches[i].end;
      final sliceEnd =
          i + 1 < pMatches.length ? pMatches[i + 1].start : contentHtml.length;
      final slice = contentHtml.substring(sliceStart, sliceEnd);

      if (headerText.startsWith('Bedeutungen:')) {
        for (final itemHtml in _extractListItemHtmls(slice)) {
          final segments = _stripSensePrefix(
            parseHtmlSegments(itemHtml, defaultLinkLanguageCode: 'de'),
          );
          if (segments.isNotEmpty) {
            bedeutungen.add(segments);
          }
        }
      } else if (headerText.startsWith('Grammatische Merkmale:')) {
        for (final itemHtml in _extractListItemHtmls(slice)) {
          final segments = _stripSensePrefix(
            parseHtmlSegments(
              itemHtml,
              defaultLinkLanguageCode: textLanguageCode,
            ),
          );
          if (segments.isNotEmpty) {
            merkmale.add(segments);
          }
        }
      } else if (headerText.startsWith('Beispiele:')) {
        for (final itemHtml in _extractListItemHtmls(slice)) {
          if (beispiele.length >= 2) break;
          final cleaned = cleanDefinitionHtml(itemHtml)
              .replaceFirst(_senseMarkerRegex, '')
              .trim();
          if (cleaned.isNotEmpty) {
            beispiele.add(cleaned);
          }
        }
      }
    }

    final rawDefs = bedeutungen.isNotEmpty ? bedeutungen : merkmale;
    if (rawDefs.isEmpty) return null;

    final capped = rawDefs.take(6).toList();
    final definitions = <WiktionaryDefinition>[];
    for (var i = 0; i < capped.length; i++) {
      final segs = capped[i];
      final text = segs.map((s) => s.text).join().trim();
      if (text.isEmpty) continue;
      definitions.add(
        WiktionaryDefinition(
          text: text,
          segments: segs,
          examples: i == 0 ? beispiele : const [],
        ),
      );
    }

    if (definitions.isEmpty) return null;
    return WiktionarySection(
      partOfSpeech: partOfSpeech,
      ipa: ipa,
      definitions: definitions,
    );
  }

  static List<String> _extractListItemHtmls(String slice) {
    final ddMatches = _ddHtmlRegex.allMatches(slice).toList();
    if (ddMatches.isNotEmpty) {
      return ddMatches.map((m) => m.group(1)!).toList();
    }
    return _liHtmlRegex.allMatches(slice).map((m) => m.group(1)!).toList();
  }

  static String? _extractDeHtmlIpa(String contentHtml) {
    final spanMatch = _ipaSpanHtmlRegex.firstMatch(contentHtml);
    if (spanMatch != null) {
      final value = cleanDefinitionHtml(spanMatch.group(1)!);
      if (value.isNotEmpty) return value;
    }
    final ddMatch = _ipaDdHtmlRegex.firstMatch(contentHtml);
    if (ddMatch != null) {
      final value = cleanDefinitionHtml(ddMatch.group(1)!);
      if (value.isNotEmpty) return value;
    }
    final plainMatch = _ipaPlainRegex.firstMatch(contentHtml);
    if (plainMatch != null) {
      final value = cleanDefinitionHtml(plainMatch.group(1)!);
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  /// Parses `https://de.wiktionary.org/w/api.php` plaintext extract JSON.
  static WiktionaryEntry? parseDeActionExtract({
    required Map<String, dynamic> data,
    required String headword,
    required String textLanguageCode,
  }) {
    final query = data['query'];
    if (query is! Map) return null;
    final pages = query['pages'];
    if (pages is! Map) return null;

    Map<dynamic, dynamic>? matchedPage;
    for (final value in pages.values) {
      if (value is Map &&
          !value.containsKey('missing') &&
          value['extract'] is String &&
          (value['extract'] as String).trim().isNotEmpty) {
        matchedPage = value;
        break;
      }
    }
    if (matchedPage == null) return null;

    final pageTitle = (matchedPage['title'] ?? headword).toString().trim();
    final extract = matchedPage['extract'] as String;
    final targetLang = textLanguageCode.toLowerCase();
    final langLabel = _deLanguageLabel(targetLang);
    if (langLabel == null) return null;

    final languageBlock = _findDeLanguageBlock(extract, langLabel);
    if (languageBlock == null) return null;

    final posBlocks = _splitHeadings(languageBlock, _l3HeadingRegex);
    final sections = <WiktionarySection>[];

    for (final block in posBlocks) {
      final section = _parseDePosBlock(
        partOfSpeech: block.heading,
        content: block.body,
      );
      if (section != null) {
        sections.add(section);
      }
    }

    if (sections.isEmpty) return null;

    return WiktionaryEntry(
      headword: pageTitle,
      languageCode: targetLang,
      wiktionaryEdition: 'de',
      sourceUrl:
          'https://de.wiktionary.org/wiki/${Uri.encodeComponent(pageTitle)}',
      sections: sections,
    );
  }

  static String? _deLanguageLabel(String code) {
    return switch (code) {
      'de' => 'Deutsch',
      'en' => 'Englisch',
      'fr' => 'Französisch',
      'cs' => 'Tschechisch',
      _ => null,
    };
  }

  static String? _findDeLanguageBlock(String extract, String langLabel) {
    final l2Blocks = _splitHeadings(extract, _l2HeadingRegex);
    final needle = '($langLabel)'.toLowerCase();
    for (final block in l2Blocks) {
      if (block.heading.toLowerCase().contains(needle)) {
        return block.body;
      }
    }
    return null;
  }

  static List<({String heading, String body})> _splitHeadings(
    String text,
    RegExp headingRegex,
  ) {
    final matches = headingRegex.allMatches(text).toList();
    if (matches.isEmpty) return const [];

    final blocks = <({String heading, String body})>[];
    for (var i = 0; i < matches.length; i++) {
      final heading = matches[i].group(1)!.trim();
      final bodyStart = matches[i].end;
      final bodyEnd = i + 1 < matches.length ? matches[i + 1].start : text.length;
      blocks.add((
        heading: heading,
        body: text.substring(bodyStart, bodyEnd),
      ));
    }
    return blocks;
  }

  static WiktionarySection? _parseDePosBlock({
    required String partOfSpeech,
    required String content,
  }) {
    String? ipa;
    final bedeutungLines = <String>[];
    final merkmalLines = <String>[];
    final beispielLines = <String>[];

    var currentSubsection = '';
    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('IPA:') && ipa == null) {
        final candidate = line.substring(4).trim();
        if (candidate.isNotEmpty) ipa = candidate;
        continue;
      }

      if (_deSubsectionHeaderRegex.hasMatch(line)) {
        currentSubsection = line.substring(0, line.length - 1).trim();
        continue;
      }

      switch (currentSubsection) {
        case 'Bedeutungen':
          final cleaned = line.replaceFirst(_senseMarkerRegex, '').trim();
          if (cleaned.isNotEmpty) bedeutungLines.add(cleaned);
        case 'Grammatische Merkmale':
          final cleaned = line.replaceFirst(_senseMarkerRegex, '').trim();
          if (cleaned.isNotEmpty) merkmalLines.add(cleaned);
        case 'Beispiele':
          if (beispielLines.length < 2) {
            final cleaned = line.replaceFirst(_senseMarkerRegex, '').trim();
            if (cleaned.isNotEmpty) beispielLines.add(cleaned);
          }
      }
    }

    final rawDefs = bedeutungLines.isNotEmpty ? bedeutungLines : merkmalLines;
    if (rawDefs.isEmpty) return null;

    final capped = rawDefs.take(6).toList();
    final definitions = <WiktionaryDefinition>[];
    for (var i = 0; i < capped.length; i++) {
      definitions.add(
        WiktionaryDefinition(
          text: capped[i],
          examples: i == 0 ? beispielLines : const [],
        ),
      );
    }

    return WiktionarySection(
      partOfSpeech: partOfSpeech.isEmpty ? 'Eintrag' : partOfSpeech,
      ipa: ipa,
      definitions: definitions,
    );
  }

  /// Parses `https://cs.wiktionary.org/w/api.php?action=parse&prop=text...` JSON
  /// including clickable internal word links, IPA, usage examples, and audio.
  static WiktionaryEntry? parseCsParseResponse({
    required Map<String, dynamic> data,
    required String headword,
    required String textLanguageCode,
  }) {
    if (data['error'] != null) return null;
    final parse = data['parse'];
    if (parse is! Map) return null;
    final html = parse['text'];
    if (html is! String || html.trim().isEmpty) return null;

    final pageTitle = (parse['title'] ?? headword).toString().trim();
    final targetLang = textLanguageCode.toLowerCase();
    final langLabel = _csLanguageLabel(targetLang);
    if (langLabel == null) return null;

    final languageHtml = _findCsLanguageBlockHtml(html, langLabel);
    if (languageHtml == null) return null;

    final h3Blocks = _splitHeadings(languageHtml, _h3HtmlRegex);
    String? languageLevelIpa;
    final combinedAudio = <String>[];
    final seenAudio = <String>{};
    void addAudioUrls(List<String> urls) {
      for (final url in urls) {
        if (seenAudio.add(url)) {
          combinedAudio.add(url);
        }
      }
    }

    final sections = <WiktionarySection>[];
    for (final block in h3Blocks) {
      final headingText = _cleanCsHeading(block.heading);
      final lowerHeading = headingText.toLowerCase();
      if (lowerHeading.startsWith('výslovnost')) {
        languageLevelIpa ??= _extractDeHtmlIpa(block.body);
        addAudioUrls(extractCsAudioUrls(block.body));
        continue;
      }
      if (lowerHeading.startsWith('význam')) {
        continue;
      }

      final h4Blocks = _splitHeadings(block.body, _h4HtmlRegex);
      String? posIpa;
      final definitions = <WiktionaryDefinition>[];
      for (final sub in h4Blocks) {
        final subHeading = _cleanCsHeading(sub.heading).toLowerCase();
        if (subHeading.startsWith('výslovnost')) {
          posIpa ??= _extractDeHtmlIpa(sub.body);
          addAudioUrls(extractCsAudioUrls(sub.body));
        } else if (subHeading.startsWith('význam')) {
          definitions.addAll(_parseCsVyznamDefinitions(sub.body));
        }
      }

      if (definitions.isNotEmpty) {
        sections.add(
          WiktionarySection(
            partOfSpeech:
                headingText.isEmpty ? 'Význam' : _capitalizeFirst(headingText),
            ipa: posIpa ?? languageLevelIpa,
            definitions: definitions.take(6).toList(),
          ),
        );
      }
    }

    if (sections.isEmpty) {
      for (final block in h3Blocks) {
        final lowerHeading = _cleanCsHeading(block.heading).toLowerCase();
        if (!lowerHeading.startsWith('význam')) continue;
        final definitions = _parseCsVyznamDefinitions(block.body);
        if (definitions.isNotEmpty) {
          sections.add(
            WiktionarySection(
              partOfSpeech: 'Význam',
              ipa: languageLevelIpa,
              definitions: definitions.take(6).toList(),
            ),
          );
          break;
        }
      }
    }

    if (sections.isEmpty) return null;

    return WiktionaryEntry(
      headword: pageTitle,
      languageCode: targetLang,
      wiktionaryEdition: 'cs',
      sourceUrl:
          'https://cs.wiktionary.org/wiki/${Uri.encodeComponent(pageTitle)}',
      sections: sections,
      audioUrls: combinedAudio,
    );
  }

  /// Extracts pronunciation audio URLs from a Czech Wiktionary HTML slice.
  static List<String> extractCsAudioUrls(String html) {
    if (html.isEmpty) return const [];
    final results = <String>[];
    final seen = <String>{};
    var recordingCount = 0;

    for (final match in _wikimediaAudioUrlRegex.allMatches(html)) {
      if (recordingCount >= 2) break;
      final candidates = buildAudioCandidates(match.group(0)!);
      if (candidates.isEmpty) continue;
      recordingCount++;
      for (final candidate in candidates) {
        if (seen.add(candidate)) {
          results.add(candidate);
        }
      }
    }

    return results;
  }

  static String? _csLanguageLabel(String code) {
    return switch (code) {
      'cs' => 'čeština',
      'fr' => 'francouzština',
      'de' => 'němčina',
      'en' => 'angličtina',
      _ => null,
    };
  }

  static String _cleanCsHeading(String rawHeadingHtml) {
    return cleanDefinitionHtml(rawHeadingHtml)
        .replaceFirst(_editBracketRegex, '')
        .trim();
  }

  static String _capitalizeFirst(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  static String? _findCsLanguageBlockHtml(String html, String langLabel) {
    final l2Blocks = _splitHeadings(html, _h2HtmlRegex);
    for (final block in l2Blocks) {
      final headingText = _cleanCsHeading(block.heading).toLowerCase();
      if (headingText == langLabel) {
        return block.body;
      }
    }
    return null;
  }

  static List<WiktionaryDefinition> _parseCsVyznamDefinitions(
    String vyznamHtml,
  ) {
    if (vyznamHtml.trim().isEmpty) return const [];
    final fragment = html_parser.parseFragment(vyznamHtml);
    final definitions = <WiktionaryDefinition>[];

    final topLevelOls = fragment.querySelectorAll('ol').where((ol) {
      var parent = ol.parent;
      while (parent != null) {
        final name = parent.localName;
        if (name == 'li' || name == 'ul' || name == 'ol' || name == 'dl') {
          return false;
        }
        parent = parent.parent;
      }
      return true;
    }).toList();

    for (final ol in topLevelOls) {
      for (final li in ol.children.where((e) => e.localName == 'li')) {
        if (definitions.length >= 6) break;

        final examples = <String>[];
        final nestedLists = li.children
            .where(
              (e) =>
                  e.localName == 'ul' ||
                  e.localName == 'ol' ||
                  e.localName == 'dl',
            )
            .toList();
        for (final listEl in nestedLists) {
          if (listEl.localName == 'ul' || listEl.localName == 'dl') {
            for (final exEl in listEl.children.where(
              (e) => e.localName == 'li' || e.localName == 'dd',
            )) {
              if (examples.length >= 2) break;
              for (final sup in exEl.querySelectorAll('sup')) {
                sup.remove();
              }
              final cleaned = cleanDefinitionHtml(exEl.innerHtml);
              if (cleaned.isNotEmpty) {
                examples.add(cleaned);
              }
            }
          }
          listEl.remove();
        }

        for (final sup in li.querySelectorAll('sup')) {
          sup.remove();
        }

        final segments = _stripSensePrefix(
          parseHtmlSegments(li.innerHtml, defaultLinkLanguageCode: 'cs'),
        );
        final text = segments.map((s) => s.text).join().trim();
        if (text.isEmpty) continue;

        definitions.add(
          WiktionaryDefinition(
            text: text,
            segments: segments,
            examples: examples,
          ),
        );
      }
      if (definitions.length >= 6) break;
    }

    return definitions;
  }

  static final RegExp _frApiSpanHtmlRegex = RegExp(
    r'<span\b[^>]*class\s*=\s*["\x27][^"\x27]*\bAPI\b[^"\x27]*["\x27][^>]*>([\s\S]*?)</span>',
    caseSensitive: false,
  );
  static final RegExp _frTitreDefRegex = RegExp(
    r'\btitredef\b',
    caseSensitive: false,
  );
  static const List<String> _frSkippedHeadings = [
    'étymologie',
    'prononciation',
    'anagrammes',
    'voir aussi',
    'références',
    'notes',
    'sources',
    'bibliographie',
    'paronymes',
    'homophones',
    'synonymes',
    'antonymes',
    'dérivés',
    'traductions',
  ];

  /// Parses `https://fr.wiktionary.org/w/api.php?action=parse&prop=text...` JSON
  /// including clickable internal word links, IPA, usage examples, and audio.
  static WiktionaryEntry? parseFrParseResponse({
    required Map<String, dynamic> data,
    required String headword,
    required String textLanguageCode,
  }) {
    if (data['error'] != null) return null;
    final parse = data['parse'];
    if (parse is! Map) return null;
    final html = parse['text'];
    if (html is! String || html.trim().isEmpty) return null;

    final pageTitle = (parse['title'] ?? headword).toString().trim();
    final targetLang = textLanguageCode.toLowerCase();
    final langLabel = _frLanguageLabel(targetLang);
    if (langLabel == null) return null;

    final languageHtml = _findFrLanguageBlockHtml(html, targetLang, langLabel);
    if (languageHtml == null) return null;

    final h3Blocks = _splitHeadings(languageHtml, _h3HtmlRegex);
    String? languageLevelIpa;
    final combinedAudio = <String>[];
    final seenAudio = <String>{};
    void addAudioUrls(List<String> urls) {
      for (final url in urls) {
        if (seenAudio.add(url)) {
          combinedAudio.add(url);
        }
      }
    }

    for (final block in h3Blocks) {
      final lowerHeading = _cleanFrHeading(block.heading).toLowerCase();
      if (lowerHeading.startsWith('prononciation')) {
        languageLevelIpa ??= _extractFrHtmlIpa(block.body);
        addAudioUrls(extractFrAudioUrls(block.body));
      }
    }
    if (combinedAudio.isEmpty) {
      addAudioUrls(extractFrAudioUrls(languageHtml));
    }

    final sections = <WiktionarySection>[];
    for (final block in h3Blocks) {
      final headingText = _cleanFrHeading(block.heading);
      final lowerHeading = headingText.toLowerCase();
      if (_frSkippedHeadings.any(lowerHeading.startsWith)) {
        continue;
      }
      final isTitreDef = _frTitreDefRegex.hasMatch(block.heading);
      final definitions = _parseFrDefinitions(block.body);
      if (definitions.isEmpty) continue;
      if (!isTitreDef && headingText.isEmpty) continue;

      final posIpa = _extractFrHtmlIpa(block.body);
      sections.add(
        WiktionarySection(
          partOfSpeech: headingText.isEmpty ? 'Définition' : headingText,
          ipa: posIpa ?? languageLevelIpa,
          definitions: definitions.take(6).toList(),
        ),
      );
    }

    if (sections.isEmpty) return null;

    return WiktionaryEntry(
      headword: pageTitle,
      languageCode: targetLang,
      wiktionaryEdition: 'fr',
      sourceUrl:
          'https://fr.wiktionary.org/wiki/${Uri.encodeComponent(pageTitle)}',
      sections: sections,
      audioUrls: combinedAudio,
    );
  }

  /// Extracts pronunciation audio URLs from a French Wiktionary HTML slice.
  static List<String> extractFrAudioUrls(String html) {
    if (html.isEmpty) return const [];
    final results = <String>[];
    final seen = <String>{};
    var recordingCount = 0;

    for (final audioMatch in _audioTagRegex.allMatches(html)) {
      if (recordingCount >= 2) break;
      final tagHtml = audioMatch.group(0)!;
      final rawSources = <String>[];
      for (final srcMatch in _sourceSrcAttrRegex.allMatches(tagHtml)) {
        final raw = (srcMatch.group(1) ?? srcMatch.group(2) ?? '').trim();
        if (raw.isNotEmpty) rawSources.add(raw);
      }
      if (rawSources.isEmpty) {
        for (final urlMatch in _wikimediaAudioUrlRegex.allMatches(tagHtml)) {
          rawSources.add(urlMatch.group(0)!);
        }
      }
      if (rawSources.isEmpty) continue;

      rawSources.sort((a, b) {
        final aMp3 = a.toLowerCase().contains('.mp3') ? 0 : 1;
        final bMp3 = b.toLowerCase().contains('.mp3') ? 0 : 1;
        return aMp3.compareTo(bMp3);
      });

      var addedForTag = false;
      for (final src in rawSources) {
        for (final candidate in buildAudioCandidates(src)) {
          if (seen.add(candidate)) {
            results.add(candidate);
            addedForTag = true;
          }
        }
      }
      if (addedForTag) {
        recordingCount++;
      }
    }

    if (results.isEmpty) {
      for (final match in _wikimediaAudioUrlRegex.allMatches(html)) {
        if (recordingCount >= 2) break;
        final candidates = buildAudioCandidates(match.group(0)!);
        if (candidates.isEmpty) continue;
        recordingCount++;
        for (final candidate in candidates) {
          if (seen.add(candidate)) {
            results.add(candidate);
          }
        }
      }
    }

    return results;
  }

  static String? _frLanguageLabel(String code) {
    return switch (code) {
      'fr' => 'français',
      'en' => 'anglais',
      'de' => 'allemand',
      'cs' => 'tchèque',
      _ => null,
    };
  }

  static String _cleanFrHeading(String rawHeadingHtml) {
    return cleanDefinitionHtml(rawHeadingHtml)
        .replaceFirst(_editBracketRegex, '')
        .trim();
  }

  static String? _findFrLanguageBlockHtml(
    String html,
    String targetLang,
    String langLabel,
  ) {
    final l2Blocks = _splitHeadings(html, _h2HtmlRegex);
    final escapedLang = RegExp.escape(targetLang);
    final sectionLangIdRegex = RegExp(
      '<span\\b[^>]*(?:class\\s*=\\s*["\x27][^"\x27]*\\bsectionlangue\\b[^"\x27]*["\x27][^>]*\\bid\\s*=\\s*["\x27]$escapedLang["\x27]|\\bid\\s*=\\s*["\x27]$escapedLang["\x27][^>]*class\\s*=\\s*["\x27][^"\x27]*\\bsectionlangue\\b[^"\x27]*["\x27])',
      caseSensitive: false,
    );

    for (final block in l2Blocks) {
      if (sectionLangIdRegex.hasMatch(block.heading)) {
        return block.body;
      }
    }
    for (final block in l2Blocks) {
      final headingText = _cleanFrHeading(block.heading).toLowerCase();
      if (headingText == langLabel) {
        return block.body;
      }
    }
    return null;
  }

  static String? _extractFrHtmlIpa(String contentHtml) {
    final apiMatch = _frApiSpanHtmlRegex.firstMatch(contentHtml);
    if (apiMatch != null) {
      final value = cleanDefinitionHtml(apiMatch.group(1)!);
      if (value.isNotEmpty) return value;
    }
    return _extractDeHtmlIpa(contentHtml);
  }

  static List<WiktionaryDefinition> _parseFrDefinitions(String blockHtml) {
    if (blockHtml.trim().isEmpty) return const [];
    final fragment = html_parser.parseFragment(blockHtml);
    final definitions = <WiktionaryDefinition>[];

    final topLevelOls = fragment.querySelectorAll('ol').where((ol) {
      var parent = ol.parent;
      while (parent != null) {
        final name = parent.localName;
        if (name == 'li' || name == 'ul' || name == 'ol' || name == 'dl') {
          return false;
        }
        parent = parent.parent;
      }
      return true;
    }).toList();

    for (final ol in topLevelOls) {
      for (final li in ol.children.where((e) => e.localName == 'li')) {
        if (definitions.length >= 6) break;

        final examples = <String>[];
        final nestedLists = li.children
            .where(
              (e) =>
                  e.localName == 'ul' ||
                  e.localName == 'ol' ||
                  e.localName == 'dl',
            )
            .toList();
        for (final listEl in nestedLists) {
          if (listEl.localName == 'ul' || listEl.localName == 'dl') {
            for (final exEl in listEl.children.where(
              (e) => e.localName == 'li' || e.localName == 'dd',
            )) {
              if (examples.length >= 2) break;
              for (final sup in exEl.querySelectorAll('sup')) {
                sup.remove();
              }
              final cleaned = cleanDefinitionHtml(exEl.innerHtml);
              if (cleaned.isNotEmpty) {
                examples.add(cleaned);
              }
            }
          }
          listEl.remove();
        }

        for (final sup in li.querySelectorAll('sup')) {
          sup.remove();
        }

        final segments = _stripSensePrefix(
          parseHtmlSegments(li.innerHtml, defaultLinkLanguageCode: 'fr'),
        );
        final text = segments.map((s) => s.text).join().trim();
        if (text.isEmpty) continue;

        definitions.add(
          WiktionaryDefinition(
            text: text,
            segments: segments,
            examples: examples,
          ),
        );
      }
      if (definitions.length >= 6) break;
    }

    return definitions;
  }
}
