import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import '../../../domain/nlp/unicode_tokenizer.dart';
import 'public_url_validator.dart';
import 'text_cleaner.dart';

class ExtractedWebArticle {
  const ExtractedWebArticle({
    required this.title,
    required this.body,
    required this.sourceName,
    required this.sourceUrl,
    this.author,
    this.languageHint,
  });

  final String title;
  final String body;
  final String sourceName;
  final String sourceUrl;
  final String? author;
  final String? languageHint;
}

/// Pure-Dart HTML5 and plain-text article extractor with paywall/login detection.
class WebArticleExtractor {
  WebArticleExtractor._();

  static const Set<String> _nonContentTags = {
    'script',
    'style',
    'noscript',
    'template',
    'svg',
    'canvas',
    'iframe',
    'nav',
    'header',
    'footer',
    'aside',
    'form',
    'button',
    'input',
    'select',
    'textarea',
    'dialog',
    'menu',
    'figure',
    'figcaption',
  };

  static const List<String> _boilerplateSubstrings = [
    'cookie-banner',
    'cookie-consent',
    'cookiebanner',
    'cookieconsent',
    'consent-banner',
    'gdpr-banner',
    'newsletter',
    'sidebar',
    'side-bar',
    'comment-list',
    'comments-section',
    'share-buttons',
    'share-bar',
    'social-share',
    'related-posts',
    'related-articles',
    'breadcrumb',
    'paywall-banner',
    'subscription-banner',
  ];

  static const Set<String> _boilerplateExactTokens = {
    'comments',
    'comment',
    'cookie',
    'cookies',
    'modal',
    'popup',
    'menu',
    'navbar',
    'footer',
    'header',
    'aside',
    'sidebar',
    'breadcrumb',
    'breadcrumbs',
  };

  static const Set<String> _protectedContainerTags = {
    'body',
    'main',
    'article',
  };

  static const Set<String> _blockTags = {
    'p',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'blockquote',
    'li',
    'pre',
  };

  static ExtractedWebArticle extractPlainText(
    String rawText, {
    required Uri sourceUri,
  }) {
    final normalized = _normalizeParagraphs(rawText);
    if (normalized.length < 40) {
      throw const UrlImportException(
        UrlImportErrorKind.emptyContent,
        'The page did not contain enough readable text.',
      );
    }

    final sourceName = _cleanHostName(sourceUri.host);
    final title = _deriveTitleFromPlainTextOrUrl(normalized, sourceUri);

    return ExtractedWebArticle(
      title: title,
      body: normalized,
      sourceName: sourceName,
      sourceUrl: sourceUri.toString(),
    );
  }

  static final RegExp _heavyStyleRegex = RegExp(
    r'<style\b[^>]*>[\s\S]*?</style>',
    caseSensitive: false,
  );
  static final RegExp _heavySvgRegex = RegExp(
    r'<svg\b[^>]*>[\s\S]*?</svg>',
    caseSensitive: false,
  );
  static final RegExp _heavyNoscriptRegex = RegExp(
    r'<noscript\b[^>]*>[\s\S]*?</noscript>',
    caseSensitive: false,
  );
  static final RegExp _heavyTemplateRegex = RegExp(
    r'<template\b[^>]*>[\s\S]*?</template>',
    caseSensitive: false,
  );
  static final RegExp _heavyNonLdJsonScriptRegex = RegExp(
    r'''<script\b(?![^>]*type\s*=\s*["']?application/ld\+json\b)[^>]*>[\s\S]*?</script>''',
    caseSensitive: false,
  );

  static String _preStripHeavyBlocks(String rawHtml) {
    return rawHtml
        .replaceAll(_heavyNonLdJsonScriptRegex, '')
        .replaceAll(_heavyStyleRegex, '')
        .replaceAll(_heavySvgRegex, '')
        .replaceAll(_heavyNoscriptRegex, '')
        .replaceAll(_heavyTemplateRegex, '');
  }

  static ExtractedWebArticle extractHtml(
    String rawHtml, {
    required Uri sourceUri,
  }) {
    final doc = html_parser.parse(_preStripHeavyBlocks(rawHtml));

    // Run paywall and login-gate checks before stripping metadata/forms.
    final jsonLdMeta = _extractJsonLdMetadata(doc);
    if (jsonLdMeta.isPaywalled || _hasPaywallMeta(doc)) {
      throw const UrlImportException(
        UrlImportErrorKind.paywallOrLoginRequired,
        'This page appears to be behind a paywall or requires a subscription.',
      );
    }
    final hasPasswordInput = doc.querySelector('input[type="password"]') != null;

    final sourceName = _extractSourceName(doc, sourceUri);
    final languageHint = _extractLanguageHint(doc);
    final title = _extractTitle(
      doc,
      sourceUri: sourceUri,
      sourceName: sourceName,
      jsonLdHeadline: jsonLdMeta.headline,
    );
    final author = _extractAuthor(doc, jsonLdAuthor: jsonLdMeta.author);

    final bodyEl = doc.body;
    if (bodyEl == null) {
      if (hasPasswordInput) {
        throw const UrlImportException(
          UrlImportErrorKind.paywallOrLoginRequired,
          'This page requires signing in to view its content.',
        );
      }
      throw const UrlImportException(
        UrlImportErrorKind.emptyContent,
        'The page did not contain enough readable text.',
      );
    }

    _stripNonContentElements(bodyEl);

    final bestContainer = _selectMainContainer(bodyEl);
    var extractedText = _extractProseFromElement(bestContainer);
    extractedText = _stripDuplicateLeadingTitle(extractedText, title);

    final wordCount = UnicodeTokenizer.countWords(extractedText);
    if (hasPasswordInput && wordCount < 60) {
      throw const UrlImportException(
        UrlImportErrorKind.paywallOrLoginRequired,
        'This page requires signing in to view its content.',
      );
    }

    if (extractedText.trim().length < 40) {
      throw const UrlImportException(
        UrlImportErrorKind.emptyContent,
        'The page did not contain enough readable text.',
      );
    }

    return ExtractedWebArticle(
      title: title,
      body: extractedText,
      sourceName: sourceName,
      sourceUrl: sourceUri.toString(),
      author: author,
      languageHint: languageHint,
    );
  }

  static bool _hasPaywallMeta(dom.Document doc) {
    for (final meta in doc.querySelectorAll('meta')) {
      final property = meta.attributes['property']?.trim().toLowerCase() ?? '';
      final name = meta.attributes['name']?.trim().toLowerCase() ?? '';
      final content = meta.attributes['content']?.trim().toLowerCase() ?? '';

      if (property == 'article:content_tier' && content == 'locked') {
        return true;
      }
      if (name == 'paywall' && content == 'true') {
        return true;
      }
    }
    return false;
  }

  static ({bool isPaywalled, String? headline, String? author})
      _extractJsonLdMetadata(dom.Document doc) {
    var isPaywalled = false;
    String? headline;
    String? author;

    void inspectNode(Object? node) {
      if (node is List) {
        for (final item in node) {
          inspectNode(item);
        }
        return;
      }
      if (node is! Map) return;

      final accessible = node['isAccessibleForFree'];
      if (accessible == false ||
          (accessible is String && accessible.trim().toLowerCase() == 'false')) {
        isPaywalled = true;
      }

      if (headline == null) {
        final rawHeadline = node['headline'];
        if (rawHeadline is String && rawHeadline.trim().isNotEmpty) {
          headline = rawHeadline.trim();
        }
      }

      author ??= _extractAuthorFromJsonLd(node['author']);

      final graph = node['@graph'];
      if (graph != null) {
        inspectNode(graph);
      }
    }

    for (final script
        in doc.querySelectorAll('script[type="application/ld+json"]')) {
      final raw = script.text.trim();
      if (raw.isEmpty) continue;
      try {
        inspectNode(jsonDecode(raw));
      } catch (_) {
        // Ignore malformed JSON-LD blocks.
      }
    }

    return (isPaywalled: isPaywalled, headline: headline, author: author);
  }

  static String? _extractAuthorFromJsonLd(Object? rawAuthor) {
    if (rawAuthor is String && rawAuthor.trim().isNotEmpty) {
      return rawAuthor.trim();
    }
    if (rawAuthor is Map) {
      final name = rawAuthor['name'];
      if (name is String && name.trim().isNotEmpty) {
        return name.trim();
      }
    }
    if (rawAuthor is List) {
      final names = <String>[];
      for (final item in rawAuthor) {
        final name = _extractAuthorFromJsonLd(item);
        if (name != null) names.add(name);
      }
      if (names.isNotEmpty) return names.join(', ');
    }
    return null;
  }

  static String _extractSourceName(dom.Document doc, Uri sourceUri) {
    final ogSite = _metaContent(doc, property: 'og:site_name');
    if (ogSite != null) return ogSite;

    final appName = _metaContent(doc, name: 'application-name');
    if (appName != null) return appName;

    return _cleanHostName(sourceUri.host);
  }

  static String _extractTitle(
    dom.Document doc, {
    required Uri sourceUri,
    required String sourceName,
    String? jsonLdHeadline,
  }) {
    final ogTitle = _metaContent(doc, property: 'og:title');
    if (ogTitle != null) return _cleanTitleSuffix(ogTitle, sourceName);

    final twitterTitle = _metaContent(doc, name: 'twitter:title');
    if (twitterTitle != null) {
      return _cleanTitleSuffix(twitterTitle, sourceName);
    }

    if (jsonLdHeadline != null && jsonLdHeadline.isNotEmpty) {
      return _cleanTitleSuffix(jsonLdHeadline, sourceName);
    }

    final scopedH1 = doc.querySelector('article h1, main h1')?.text.trim();
    if (scopedH1 != null && scopedH1.isNotEmpty) {
      return _cleanTitleSuffix(scopedH1, sourceName);
    }

    final anyH1 = doc.querySelector('h1')?.text.trim();
    if (anyH1 != null && anyH1.isNotEmpty) {
      return _cleanTitleSuffix(anyH1, sourceName);
    }

    final titleEl = doc.querySelector('title')?.text.trim();
    if (titleEl != null && titleEl.isNotEmpty) {
      return _cleanTitleSuffix(titleEl, sourceName);
    }

    return _deriveTitleFromUrl(sourceUri);
  }

  static String _cleanTitleSuffix(String title, String sourceName) {
    var cleaned = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (sourceName.isEmpty) return cleaned;

    final lowerSource = sourceName.toLowerCase();
    for (final sep in const [' | ', ' - ', ' — ', ' – ']) {
      final idx = cleaned.lastIndexOf(sep);
      if (idx > 8) {
        final suffix = cleaned.substring(idx + sep.length).trim().toLowerCase();
        if (suffix == lowerSource) {
          cleaned = cleaned.substring(0, idx).trim();
          break;
        }
      }
    }
    return cleaned;
  }

  static String? _extractAuthor(dom.Document doc, {String? jsonLdAuthor}) {
    final metaAuthor = _metaContent(doc, name: 'author');
    if (metaAuthor != null) return metaAuthor;
    return jsonLdAuthor;
  }

  static String? _extractLanguageHint(dom.Document doc) {
    final raw = doc.documentElement?.attributes['lang']?.trim();
    if (raw == null || raw.isEmpty) return null;
    final primary = raw.split(RegExp(r'[-_]')).first.toLowerCase();
    if (RegExp(r'^[a-z]{2,3}$').hasMatch(primary)) {
      return primary;
    }
    return null;
  }

  static String? _metaContent(
    dom.Document doc, {
    String? name,
    String? property,
  }) {
    for (final meta in doc.querySelectorAll('meta')) {
      final matchesName = name != null &&
          meta.attributes['name']?.trim().toLowerCase() == name.toLowerCase();
      final matchesProp = property != null &&
          meta.attributes['property']?.trim().toLowerCase() ==
              property.toLowerCase();
      if (matchesName || matchesProp) {
        final content = meta.attributes['content']?.trim();
        if (content != null && content.isNotEmpty) {
          return content.replaceAll(RegExp(r'\s+'), ' ').trim();
        }
      }
    }
    return null;
  }

  static void _stripNonContentElements(dom.Element root) {
    final toRemove = <dom.Element>[];

    void walk(dom.Element el) {
      final tag = el.localName?.toLowerCase() ?? '';
      if (el != root && _shouldStripElement(el, tag)) {
        toRemove.add(el);
        return;
      }
      for (final child in el.children) {
        walk(child);
      }
    }

    walk(root);
    for (final el in toRemove) {
      el.remove();
    }
  }

  static bool _shouldStripElement(dom.Element el, String tag) {
    if (_nonContentTags.contains(tag)) return true;

    if (el.attributes.containsKey('hidden')) return true;
    final ariaHidden = el.attributes['aria-hidden']?.trim().toLowerCase();
    if (ariaHidden == 'true') return true;

    if (_protectedContainerTags.contains(tag)) return false;

    final role = el.attributes['role']?.trim().toLowerCase() ?? '';
    if (role == 'navigation' || role == 'banner' || role == 'contentinfo') {
      return true;
    }

    final combined =
        '${el.attributes['class'] ?? ''} ${el.attributes['id'] ?? ''}'
            .toLowerCase();
    if (combined.trim().isEmpty) return false;

    // Never drop elements explicitly marking the main article/content container.
    if (combined.contains('article-body') ||
        combined.contains('post-content') ||
        combined.contains('entry-content') ||
        combined.contains('main-content')) {
      return false;
    }

    for (final pattern in _boilerplateSubstrings) {
      if (combined.contains(pattern)) return true;
    }

    final tokens = combined.split(RegExp(r'[\s_\-:]+'));
    for (final token in tokens) {
      if (_boilerplateExactTokens.contains(token)) {
        return true;
      }
    }

    return false;
  }

  static dom.Element _selectMainContainer(dom.Element body) {
    final articles = body.querySelectorAll('article');
    if (articles.isNotEmpty) {
      final bestArticle = _pickHighestScored(articles);
      final words =
          UnicodeTokenizer.countWords(_extractProseFromElement(bestArticle));
      if (words >= 40) return bestArticle;
    }

    final mains = body.querySelectorAll('main, [role="main"]');
    if (mains.isNotEmpty) {
      final bestMain = _pickHighestScored(mains);
      final words =
          UnicodeTokenizer.countWords(_extractProseFromElement(bestMain));
      if (words >= 40) return bestMain;
    }

    final candidates = body.querySelectorAll('section, div');
    if (candidates.isEmpty) return body;

    dom.Element best = body;
    var bestScore = _scoreElement(body);

    for (final el in candidates) {
      if (el.querySelectorAll('p, blockquote').isEmpty) continue;
      final score = _scoreElement(el);
      if (score > bestScore) {
        bestScore = score;
        best = el;
      }
    }

    return best;
  }

  static dom.Element _pickHighestScored(List<dom.Element> elements) {
    var best = elements.first;
    var bestScore = _scoreElement(best);
    for (var i = 1; i < elements.length; i++) {
      final score = _scoreElement(elements[i]);
      if (score > bestScore) {
        bestScore = score;
        best = elements[i];
      }
    }
    return best;
  }

  static double _scoreElement(dom.Element el) {
    final blocks = el.querySelectorAll('p, blockquote, li');
    if (blocks.isEmpty) return 0;

    var textLength = 0;
    var paragraphBonus = 0.0;
    for (final block in blocks) {
      final len = block.text.trim().length;
      if (len < 20) continue;
      textLength += len;
      if (block.localName == 'p' || block.localName == 'blockquote') {
        paragraphBonus += 15;
      }
    }
    if (textLength == 0) return 0;

    var linkLength = 0;
    for (final anchor in el.querySelectorAll('a')) {
      linkLength += anchor.text.trim().length;
    }

    final linkDensity = (linkLength / textLength).clamp(0.0, 1.0);
    return (textLength + paragraphBonus) * (1.0 - linkDensity * 0.85);
  }

  static String _extractProseFromElement(dom.Element container) {
    final chunks = <String>[];

    void collect(dom.Element el) {
      final tag = el.localName?.toLowerCase() ?? '';
      if (_blockTags.contains(tag)) {
        // Avoid double-counting nested block elements such as <li><p>...</p></li>.
        final hasNestedBlock = el.children.any(
          (child) => _blockTags.contains(child.localName?.toLowerCase() ?? ''),
        );
        if (!hasNestedBlock) {
          final cleaned = TextCleaner.cleanHtmlToPlainText(el.innerHtml)
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          if (cleaned.isNotEmpty) {
            chunks.add(cleaned);
          }
          return;
        }
      }
      for (final child in el.children) {
        collect(child);
      }
    }

    collect(container);
    if (chunks.isNotEmpty) {
      return _normalizeParagraphs(chunks.join('\n\n'));
    }

    return _normalizeParagraphs(
      TextCleaner.cleanHtmlToPlainText(container.innerHtml),
    );
  }

  static String _stripDuplicateLeadingTitle(String body, String title) {
    final paragraphs = body
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (paragraphs.length <= 1) return body;

    if (paragraphs.first.toLowerCase() == title.trim().toLowerCase()) {
      return paragraphs.sublist(1).join('\n\n');
    }
    return body;
  }

  static String _normalizeParagraphs(String text) {
    final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final paragraphs = normalized
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((p) => p.isNotEmpty)
        .toList();
    return paragraphs.join('\n\n');
  }

  static String _cleanHostName(String host) {
    final lower = host.trim().toLowerCase();
    return lower.startsWith('www.') ? lower.substring(4) : lower;
  }

  static String _deriveTitleFromPlainTextOrUrl(String text, Uri uri) {
    final firstLine = text.split('\n').first.trim();
    if (firstLine.isNotEmpty && firstLine.length <= 90) {
      return firstLine;
    }
    return _deriveTitleFromUrl(uri);
  }

  static String _deriveTitleFromUrl(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
    if (segments.isEmpty) return _cleanHostName(uri.host);
    var last = segments.last;
    try {
      last = Uri.decodeComponent(last);
    } on ArgumentError {
      // Keep raw segment.
    }
    last = last.replaceAll(RegExp(r'\.(?:txt|html?|php)$', caseSensitive: false), '');
    last = last.replaceAll(RegExp(r'[-_]+'), ' ').trim();
    return last.isNotEmpty ? last : _cleanHostName(uri.host);
  }
}
