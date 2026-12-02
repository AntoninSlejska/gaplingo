import '../../../domain/nlp/unicode_tokenizer.dart';

class TextCleaner {
  static final RegExp _trailingSectionRegex = RegExp(
    r'^={2,}\s*(?:references|see also|external links|notes|further reading|bibliography|einzelnachweise|weblinks|literatur|siehe auch|quellen|anmerkungen)\s*={2,}\s*$',
    caseSensitive: false,
    multiLine: true,
  );

  static final RegExp _headingLineRegex = RegExp(
    r'^={2,}\s*(.+?)\s*={2,}\s*$',
    multiLine: true,
  );

  static final RegExp _footnoteBracketRegex = RegExp(
    r'\[(?:\d+|bearbeiten|edit|citation needed|note \d+)\]',
    caseSensitive: false,
  );

  static final RegExp _scriptStyleFigureRegex = RegExp(
    r'<(script|style|figure|figcaption)\b[^>]*>[\s\S]*?</\1>',
    caseSensitive: false,
  );

  static final RegExp _blockTagEndRegex = RegExp(
    r'</(?:p|div|h[1-6]|li|blockquote)>|<br\s*/?>',
    caseSensitive: false,
  );

  static final RegExp _anyTagRegex = RegExp(r'<[^>]+>');
  static final RegExp _htmlCommentRegex = RegExp(r'<!--[\s\S]*?-->');
  static final RegExp _tagTokenRegex = RegExp(
    r'<(/?)([a-zA-Z][a-zA-Z0-9:-]*)([^>]*)>',
  );
  static final RegExp _classAttrRegex = RegExp(
    r'''class\s*=\s*["']([^"']*)["']''',
    caseSensitive: false,
  );
  static final RegExp _idAttrRegex = RegExp(
    r'''id\s*=\s*["']([^"']*)["']''',
    caseSensitive: false,
  );
  static final RegExp _decimalEntityRegex = RegExp(r'&#(\d+);');
  static final RegExp _hexEntityRegex = RegExp(r'&#x([0-9a-fA-F]+);');
  static final RegExp _sentenceEndingRegex = RegExp(r'[.!?…]["”»\)\]]*$');
  static final RegExp _letterRegex = RegExp(r'\p{L}', unicode: true);

  static const Set<String> _voidTags = {
    'area',
    'base',
    'br',
    'col',
    'embed',
    'hr',
    'img',
    'input',
    'link',
    'meta',
    'param',
    'source',
    'track',
    'wbr',
  };

  static const Set<String> _skipTags = {
    'script',
    'style',
    'table',
    'sup',
    'nav',
    'figure',
    'figcaption',
  };

  static const Set<String> _skipClasses = {
    'ws-noexport',
    'noprint',
    'mw-editsection',
    'toc',
    'navbox',
    'plainsister',
    'ws-header',
    'wst-header',
    'ws-pagenum',
    'pagenum',
    'pagenum-inner',
    'headertemplate',
    'licensecontainer',
    'accontainer',
    'catlinks',
    'mw-disambig',
  };

  static const Set<String> _skipIds = {'textdaten', 'toc'};

  static const Map<String, String> _namedEntities = {
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&apos;': "'",
    '&nbsp;': ' ',
    '&ndash;': '–',
    '&mdash;': '—',
    '&lsquo;': '‘',
    '&rsquo;': '’',
    '&ldquo;': '“',
    '&rdquo;': '”',
    '&sbquo;': '‚',
    '&bdquo;': '„',
    '&laquo;': '«',
    '&raquo;': '»',
    '&hellip;': '…',
  };

  static String cleanMediaWikiPlainText(String raw) {
    var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    final trailingMatch = _trailingSectionRegex.firstMatch(text);
    if (trailingMatch != null) {
      text = text.substring(0, trailingMatch.start);
    }

    text = text.replaceAll(_headingLineRegex, '');
    text = text.replaceAll(_footnoteBracketRegex, '');

    final normalized = _normalizeWhitespace(text);
    return _stripStrayLeadingNavLines(normalized);
  }

  static String cleanHtmlToPlainText(String html) {
    var text = html.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    text = text.replaceAll(_htmlCommentRegex, '');
    text = text.replaceAll(_scriptStyleFigureRegex, '\n');
    text = text.replaceAll(_blockTagEndRegex, '\n\n');
    text = text.replaceAll(_anyTagRegex, '');
    text = _decodeHtmlEntities(text);

    return _normalizeWhitespace(text);
  }

  static String cleanMediaWikiHtml(String html) {
    final stripped = _stripSkippedHtmlElements(html);
    var text = cleanHtmlToPlainText(stripped);
    text = text.replaceAll(_footnoteBracketRegex, '');
    text = _normalizeWhitespace(text);
    return stripLeadingMetadata(text);
  }

  static String _stripSkippedHtmlElements(String html) {
    final cleanHtml = html
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(_htmlCommentRegex, '');

    final out = StringBuffer();
    var cursor = 0;
    var skipDepth = 0;

    for (final match in _tagTokenRegex.allMatches(cleanHtml)) {
      if (skipDepth == 0 && match.start > cursor) {
        out.write(cleanHtml.substring(cursor, match.start));
      }
      cursor = match.end;

      final isClosing = match.group(1) == '/';
      final tagName = match.group(2)!.toLowerCase();
      final attrs = match.group(3) ?? '';
      final isSelfClosing =
          attrs.trimRight().endsWith('/') || _voidTags.contains(tagName);

      if (skipDepth > 0) {
        if (isClosing) {
          skipDepth = skipDepth > 0 ? skipDepth - 1 : 0;
        } else if (!isSelfClosing) {
          skipDepth++;
        }
        continue;
      }

      if (!isClosing && _shouldSkipTag(tagName, attrs)) {
        if (!isSelfClosing) {
          skipDepth = 1;
        }
        continue;
      }

      out.write(match.group(0)!);
    }

    if (skipDepth == 0 && cursor < cleanHtml.length) {
      out.write(cleanHtml.substring(cursor));
    }
    return out.toString();
  }

  static bool _shouldSkipTag(String tagName, String attrs) {
    if (_skipTags.contains(tagName)) return true;

    final classMatch = _classAttrRegex.firstMatch(attrs);
    if (classMatch != null) {
      final classes = classMatch
          .group(1)!
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((c) => c.isNotEmpty);
      for (final c in classes) {
        if (_skipClasses.contains(c)) return true;
      }
    }

    final idMatch = _idAttrRegex.firstMatch(attrs);
    if (idMatch != null) {
      final idVal = idMatch.group(1)!.trim().toLowerCase();
      if (_skipIds.contains(idVal)) return true;
    }

    return false;
  }

  static String stripLeadingMetadata(String text) {
    final paragraphs = text
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (paragraphs.length <= 1) return text;

    var idx = 0;
    while (idx < paragraphs.length - 1 && _isFrontMatterParagraph(paragraphs[idx])) {
      idx++;
    }

    if (idx == 0) return text;
    final remaining = paragraphs.sublist(idx);
    if (remaining.isEmpty) return text;
    return remaining.join('\n\n');
  }

  static String _stripStrayLeadingNavLines(String text) {
    final paragraphs = text
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (paragraphs.length <= 1) return text;

    var idx = 0;
    while (idx < paragraphs.length - 1 && _isNavOnlyParagraph(paragraphs[idx])) {
      idx++;
    }
    return idx == 0 ? text : paragraphs.sublist(idx).join('\n\n');
  }

  static bool _isNavOnlyParagraph(String p) {
    final lower = p.toLowerCase();
    return p == '→' ||
        p == '←' ||
        p == '↑' ||
        p.startsWith('→') ||
        p.startsWith('←') ||
        lower.startsWith('sister projects:') ||
        lower.startsWith('schwesterprojekte:');
  }

  static bool _isFrontMatterParagraph(String p) {
    if (_isNavOnlyParagraph(p)) return true;

    final letterMatches = _letterRegex.allMatches(p).length;
    if (letterMatches >= 4 && p == p.toUpperCase() && p != p.toLowerCase()) {
      return true;
    }

    final wordCount = UnicodeTokenizer.countWords(p);
    if (wordCount <= 6 && !_sentenceEndingRegex.hasMatch(p)) {
      return true;
    }

    return false;
  }

  static String _decodeHtmlEntities(String input) {
    var out = input;
    for (final entry in _namedEntities.entries) {
      out = out.replaceAll(entry.key, entry.value);
    }
    out = out.replaceAllMapped(_decimalEntityRegex, (m) {
      final code = int.tryParse(m.group(1)!);
      if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
      return String.fromCharCode(code);
    });
    out = out.replaceAllMapped(_hexEntityRegex, (m) {
      final code = int.tryParse(m.group(1)!, radix: 16);
      if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
      return String.fromCharCode(code);
    });
    return out;
  }

  static String _normalizeWhitespace(String text) {
    final lines = text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .toList();
    final joined = lines.join('\n');
    return joined.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  static ({String excerpt, bool isTrimmed}) makeReadingExcerpt(
    String fullText, {
    int minWords = 160,
    int maxWords = 400,
  }) {
    final cleanFull = fullText.trim();
    final totalWords = UnicodeTokenizer.countWords(cleanFull);
    if (totalWords <= maxWords) {
      return (excerpt: cleanFull, isTrimmed: false);
    }

    final paragraphs = UnicodeTokenizer.splitParagraphs(cleanFull);
    if (paragraphs.isEmpty) {
      return (excerpt: cleanFull, isTrimmed: false);
    }

    final selected = <String>[];
    var accWords = 0;

    for (final paragraph in paragraphs) {
      final pWords = UnicodeTokenizer.countWords(paragraph);
      if (selected.isEmpty) {
        if (pWords > maxWords) {
          final trimmedPara = _trimParagraphAtSentence(paragraph, maxWords);
          final trimmedCount = UnicodeTokenizer.countWords(trimmedPara);
          return (
            excerpt: trimmedPara,
            isTrimmed: (totalWords - trimmedCount) >= 50,
          );
        }
        selected.add(paragraph);
        accWords += pWords;
        continue;
      }

      if (accWords >= minWords && accWords + pWords > maxWords) {
        break;
      }

      selected.add(paragraph);
      accWords += pWords;

      if (accWords >= maxWords) {
        break;
      }
    }

    final excerpt = selected.join('\n\n');
    final excerptWords = UnicodeTokenizer.countWords(excerpt);
    return (
      excerpt: excerpt,
      isTrimmed: (totalWords - excerptWords) >= 50,
    );
  }

  static String _trimParagraphAtSentence(String paragraph, int maxWords) {
    final sentences = UnicodeTokenizer.splitSentences(paragraph);
    if (sentences.length <= 1) {
      final words = paragraph.split(RegExp(r'\s+'));
      if (words.length <= maxWords) return paragraph;
      return '${words.take(maxWords).join(' ')}…';
    }

    final buffer = <String>[];
    var count = 0;
    for (final sentence in sentences) {
      final sWords = UnicodeTokenizer.countWords(sentence);
      if (buffer.isNotEmpty && count + sWords > maxWords) break;
      buffer.add(sentence);
      count += sWords;
    }
    return buffer.join(' ');
  }
}
