import 'dart:math';

import 'package:dio/dio.dart';

import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'text_cleaner.dart';

class MediaWikiSourceAdapter implements TextSourceAdapter {
  MediaWikiSourceAdapter({
    required this.config,
    required this.languageCode,
    required this.dio,
    Random? random,
  }) : _random = random ?? Random();

  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static final RegExp _wordTokenRegex = RegExp(
    r'[\p{L}\p{N}]+',
    unicode: true,
  );

  final LanguageSourceConfig config;
  final String languageCode;
  final Dio dio;
  final Random _random;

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
    final safeLimit = limit.clamp(1, 20);
    if (config.preferHtmlParse) {
      final rawLimit = (safeLimit * 2).clamp(safeLimit, 35);
      final category = config.featuredCategory;
      if (category != null && category.isNotEmpty) {
        final letter = _alphabet[_random.nextInt(_alphabet.length)];
        var items = await _fetchCategory(
          category: category,
          languageCode: languageCode,
          limit: rawLimit,
          targetCount: safeLimit,
          startPrefix: letter,
        );
        if (items.length < 5) {
          items = await _fetchCategory(
            category: category,
            languageCode: languageCode,
            limit: rawLimit,
            targetCount: safeLimit,
          );
        }
        final shuffled = List<RemoteTextPreview>.from(items)..shuffle(_random);
        return shuffled;
      }

      final response = await dio.get<Map<String, dynamic>>(
        _endpoint,
        queryParameters: {
          'action': 'query',
          'generator': 'random',
          'grnnamespace': '0',
          'grnlimit': '$safeLimit',
          'prop': 'extracts|info|pageprops|links',
          'ppprop': 'disambiguation',
          'exintro': '1',
          'exlimit': 'max',
          'exchars': '500',
          'explaintext': '1',
          'inprop': 'url',
          'plnamespace': '0',
          'pllimit': 'max',
          'format': 'json',
          'origin': '*',
        },
      );
      return _parseFeedPages(
        response.data,
        languageCode: languageCode,
        limit: safeLimit,
      );
    }

    final category = config.featuredCategory;
    if (category != null && category.isNotEmpty) {
      final letter = _alphabet[_random.nextInt(_alphabet.length)];
      var items = await _fetchCategory(
        category: category,
        languageCode: languageCode,
        limit: safeLimit,
        targetCount: safeLimit,
        startPrefix: letter,
      );
      if (items.length < 5) {
        items = await _fetchCategory(
          category: category,
          languageCode: languageCode,
          limit: safeLimit,
          targetCount: safeLimit,
        );
      }
      final shuffled = List<RemoteTextPreview>.from(items)..shuffle(_random);
      return shuffled;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'action': 'query',
        'generator': 'random',
        'grnnamespace': '0',
        'grnlimit': '$safeLimit',
        'prop': 'extracts|info|pageprops',
        'ppprop': 'disambiguation',
        'exintro': '1',
        'exlimit': '$safeLimit',
        'exchars': '500',
        'explaintext': '1',
        'inprop': 'url',
        'format': 'json',
        'origin': '*',
      },
    );
    return _parsePages(response.data, languageCode: languageCode);
  }

  Future<List<RemoteTextPreview>> _fetchCategory({
    required String category,
    required String languageCode,
    required int limit,
    required int targetCount,
    String? startPrefix,
  }) async {
    final queryParameters = <String, dynamic>{
      'action': 'query',
      'generator': 'categorymembers',
      'gcmtitle': category,
      'gcmnamespace': '0',
      'gcmlimit': '$limit',
      'gcmstartsortkeyprefix': ?startPrefix,
      'prop': config.preferHtmlParse
          ? 'extracts|info|pageprops|links'
          : 'extracts|info|pageprops',
      'ppprop': 'disambiguation',
      'exintro': '1',
      'exlimit': config.preferHtmlParse ? 'max' : '$limit',
      'exchars': '500',
      'explaintext': '1',
      'inprop': 'url',
      if (config.preferHtmlParse) 'plnamespace': '0',
      if (config.preferHtmlParse) 'pllimit': 'max',
      'format': 'json',
      'origin': '*',
    };
    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: queryParameters,
    );
    return _parseFeedPages(
      response.data,
      languageCode: languageCode,
      limit: targetCount,
    );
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

    final safeLimit = limit.clamp(1, 20);
    final fetchLimit =
        config.preferHtmlParse ? (safeLimit * 2).clamp(safeLimit, 35) : safeLimit;
    final offset = page > 1 ? (page - 1) * fetchLimit : 0;
    final searchFuture = dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': trimmed,
        'gsrnamespace': '0',
        'gsrlimit': '$fetchLimit',
        if (offset > 0) 'gsroffset': '$offset',
        'prop': config.preferHtmlParse
            ? 'extracts|info|pageprops|links'
            : 'extracts|info|pageprops',
        'ppprop': 'disambiguation',
        'exintro': '1',
        'exlimit': config.preferHtmlParse ? 'max' : '$fetchLimit',
        'exchars': '500',
        'explaintext': '1',
        'inprop': 'url',
        if (config.preferHtmlParse) 'plnamespace': '0',
        if (config.preferHtmlParse) 'pllimit': 'max',
        'format': 'json',
        'origin': '*',
      },
    );

    if (config.preferHtmlParse && page == 1) {
      final exactFuture = _fetchExactTitlePreview(
        query: trimmed,
        languageCode: languageCode,
      );
      final response = await searchFuture;
      final exactPreview = await exactFuture;
      final results = await _parseFeedPages(
        response.data,
        languageCode: languageCode,
        limit: safeLimit,
        searchQuery: trimmed,
      );
      if (exactPreview == null) {
        return results;
      }

      final combined = <RemoteTextPreview>[exactPreview];
      final seenUrls = <String>{exactPreview.sourceUrl};
      final seenTitles = <String>{exactPreview.title.toLowerCase()};
      for (final item in results) {
        if (combined.length >= safeLimit) break;
        final lowerTitle = item.title.toLowerCase();
        if (!seenUrls.add(item.sourceUrl) || !seenTitles.add(lowerTitle)) {
          continue;
        }
        combined.add(item);
      }
      return combined;
    }

    final response = await searchFuture;
    return _parseFeedPages(
      response.data,
      languageCode: languageCode,
      limit: safeLimit,
      searchQuery: trimmed,
    );
  }

  Future<RemoteTextPreview?> _fetchExactTitlePreview({
    required String query,
    required String languageCode,
  }) async {
    if (query.isEmpty || query.contains('|')) return null;

    try {
      final response = await dio.get<Map<String, dynamic>>(
        _endpoint,
        queryParameters: {
          'action': 'query',
          'titles': query,
          'redirects': '1',
          'prop': 'extracts|info|pageprops|links',
          'ppprop': 'disambiguation',
          'exintro': '1',
          'exlimit': 'max',
          'exchars': '500',
          'explaintext': '1',
          'inprop': 'url',
          'plnamespace': '0',
          'pllimit': 'max',
          'format': 'json',
          'origin': '*',
        },
      );
      final pagesMap =
          (response.data?['query'] as Map<String, dynamic>?)?['pages']
              as Map<String, dynamic>?;
      if (pagesMap == null || pagesMap.isEmpty) return null;

      for (final rawPage in pagesMap.values) {
        if (rawPage is! Map<String, dynamic>) continue;
        if (rawPage.containsKey('missing') || rawPage.containsKey('invalid')) {
          continue;
        }
        if ((rawPage['ns'] as int? ?? 0) != 0) continue;
        final pageProps = rawPage['pageprops'] as Map<String, dynamic>?;
        if (pageProps != null && pageProps.containsKey('disambiguation')) {
          continue;
        }

        final title = (rawPage['title'] as String? ?? '').trim();
        if (title.isEmpty || _isUnwantedPage(title)) continue;
        final rawExtract = rawPage['extract'] as String? ?? '';
        final cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
        if (_isUnwantedExtract(cleaned)) continue;
        if (cleaned.length < 80 && !config.allowEmptyPreviewExtract) continue;

        final analysis = _analyzeCollectionLinks(
          title: title,
          cleaned: cleaned,
          page: rawPage,
        );
        return _buildPreviewFromPage(
          rawPage,
          title: title,
          cleaned: cleaned,
          languageCode: languageCode,
          isCollection: analysis.isCollection,
          estimatedChapterCount: analysis.estimatedChapters,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview) async {
    if (config.preferHtmlParse) {
      final parsed = await _fetchViaParseApi(preview);
      if (parsed.body.length >= 40 || parsed.chapters.length >= 2) {
        return RemoteTextFull(
          sourceId: id,
          sourceName: displayName,
          sourceUrl: preview.sourceUrl,
          languageCode: preview.languageCode,
          title: preview.title,
          body: parsed.body,
          license: licenseName,
          author: '$displayName Contributors',
          chapters: parsed.chapters,
        );
      }
    }

    final queryParams = <String, dynamic>{
      'action': 'query',
      'prop': 'extracts|info',
      'explaintext': '1',
      'inprop': 'url',
      'format': 'json',
      'origin': '*',
    };

    if (preview.remoteId != null && preview.remoteId!.isNotEmpty) {
      queryParams['pageids'] = preview.remoteId;
    } else {
      queryParams['titles'] = preview.title;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: queryParams,
    );

    final pagesMap =
        (response.data?['query'] as Map<String, dynamic>?)?['pages']
            as Map<String, dynamic>?;
    if (pagesMap == null || pagesMap.isEmpty) {
      throw StateError('Article not found on $displayName');
    }

    final page = pagesMap.values.first as Map<String, dynamic>;
    final resolvedTitle = (page['title'] as String?) ?? preview.title;
    final rawExtract = page['extract'] as String? ?? '';
    var cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
    var chapters = const <RemoteChapterRef>[];

    if (cleaned.length < 80) {
      final parsed = await _fetchViaParseApi(preview, overrideTitle: resolvedTitle);
      if (parsed.body.length >= 80 || parsed.chapters.length >= 2) {
        if (parsed.body.isNotEmpty) {
          cleaned = parsed.body;
        }
        chapters = parsed.chapters;
      }
    }

    final body = cleaned.isNotEmpty ? cleaned : preview.excerpt;

    return RemoteTextFull(
      sourceId: id,
      sourceName: displayName,
      sourceUrl: (page['fullurl'] as String?) ?? preview.sourceUrl,
      languageCode: preview.languageCode,
      title: resolvedTitle,
      body: body,
      license: licenseName,
      author: '$displayName Contributors',
      chapters: chapters,
    );
  }

  Future<({String body, List<RemoteChapterRef> chapters})> _fetchViaParseApi(
    RemoteTextPreview preview, {
    String? overrideTitle,
  }) async {
    final params = <String, dynamic>{
      'action': 'parse',
      'prop': 'text',
      'disableeditsection': '1',
      'format': 'json',
      'origin': '*',
    };
    if (preview.remoteId != null && preview.remoteId!.isNotEmpty) {
      params['pageid'] = preview.remoteId;
    } else {
      params['page'] = overrideTitle ?? preview.title;
    }

    final response = await dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: params,
    );
    final parseMap = response.data?['parse'] as Map<String, dynamic>?;
    final textMap = parseMap?['text'] as Map<String, dynamic>?;
    final html = textMap?['*'] as String? ?? '';
    if (html.isEmpty) {
      return (body: '', chapters: const <RemoteChapterRef>[]);
    }
    final resolvedTitle =
        (parseMap?['title'] as String?) ?? overrideTitle ?? preview.title;
    final body = TextCleaner.cleanMediaWikiHtml(html);
    final chapters = TextCleaner.extractWikisourceChapters(
      html,
      pageTitle: resolvedTitle,
      baseUrl: config.baseUrl,
      cleanedProseBody: body,
    );
    return (body: body, chapters: chapters);
  }

  @override
  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  }) async {
    final uri = Uri.tryParse(sourceUrl);
    final segments = uri?.pathSegments ?? const <String>[];
    final wikiIdx = segments.indexOf('wiki');
    final titleSegments = wikiIdx >= 0 && wikiIdx + 1 < segments.length
        ? segments.sublist(wikiIdx + 1)
        : segments;
    final title = titleSegments
        .where((s) => s.isNotEmpty)
        .map((s) => s.replaceAll('_', ' '))
        .join('/');
    if (title.isEmpty) {
      throw ArgumentError('Cannot determine article title from $sourceUrl');
    }
    return fetchFull(
      RemoteTextPreview(
        sourceId: id,
        sourceName: displayName,
        sourceUrl: sourceUrl,
        languageCode: languageCode,
        title: title,
        excerpt: '',
        license: licenseName,
      ),
    );
  }

  Future<List<RemoteTextPreview>> _parseFeedPages(
    Map<String, dynamic>? data, {
    required String languageCode,
    required int limit,
    String? searchQuery,
  }) async {
    if (!config.preferHtmlParse) {
      return _parsePages(data, languageCode: languageCode);
    }

    final query = data?['query'] as Map<String, dynamic>?;
    final pagesMap = query?['pages'] as Map<String, dynamic>?;
    if (pagesMap == null || pagesMap.isEmpty) {
      return const [];
    }

    final continueMap = data?['continue'] as Map<String, dynamic>?;
    final hasPlContinue = continueMap?.containsKey('plcontinue') ?? false;

    final pages = pagesMap.values.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) {
        final idxA = a['index'] as int? ?? 9999;
        final idxB = b['index'] as int? ?? 9999;
        return idxA.compareTo(idxB);
      });

    // Keep track of slots in original feed order.
    final slots =
        <({String? directKey, String? parentKey, RemoteTextPreview? fallbackPreview})>[];
    final rootPreviews = <String, RemoteTextPreview>{};
    final parentTitlesToResolve = <String, String>{}; // lower -> display title
    final truncatedRootTitles = <String, String>{}; // lower -> display title

    for (final page in pages) {
      if (page.containsKey('missing')) continue;
      final pageProps = page['pageprops'] as Map<String, dynamic>?;
      if (pageProps != null && pageProps.containsKey('disambiguation')) {
        continue;
      }

      final title = (page['title'] as String? ?? '').trim();
      if (title.isEmpty || _isUnwantedPage(title)) continue;

      final rawExtract = page['extract'] as String? ?? '';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
      if (_isUnwantedExtract(cleaned)) continue;

      if (title.contains('/')) {
        final slashIdx = title.lastIndexOf('/');
        final parentTitle = title.substring(0, slashIdx).trim();
        final leafTitle = title.substring(slashIdx + 1).trim();
        final keepSubpageDirectly = searchQuery != null &&
            (parentTitle.isEmpty ||
                _isUnwantedPage(parentTitle) ||
                _leafTitleMatchesQuery(
                  parentTitle: parentTitle,
                  leafTitle: leafTitle,
                  query: searchQuery,
                ));
        if (!keepSubpageDirectly) {
          if (parentTitle.isEmpty || _isUnwantedPage(parentTitle)) continue;
          final lowerParent = parentTitle.toLowerCase();
          parentTitlesToResolve.putIfAbsent(lowerParent, () => parentTitle);
          RemoteTextPreview? fallbackPreview;
          if (searchQuery != null &&
              (cleaned.length >= 80 || config.allowEmptyPreviewExtract)) {
            final fallbackAnalysis = _analyzeCollectionLinks(
              title: title,
              cleaned: cleaned,
              page: page,
            );
            fallbackPreview = _buildPreviewFromPage(
              page,
              title: title,
              cleaned: cleaned,
              languageCode: languageCode,
              isCollection: fallbackAnalysis.isCollection,
              estimatedChapterCount: fallbackAnalysis.estimatedChapters,
            );
          }
          slots.add((
            directKey: null,
            parentKey: lowerParent,
            fallbackPreview: fallbackPreview,
          ));
          continue;
        }
      }

      if (cleaned.length < 80 && !config.allowEmptyPreviewExtract) continue;

      final analysis = _analyzeCollectionLinks(title: title, cleaned: cleaned, page: page);
      final lowerTitle = title.toLowerCase();

      if (!analysis.isCollection &&
          cleaned.length < 80 &&
          page['links'] == null &&
          hasPlContinue) {
        truncatedRootTitles[lowerTitle] = title;
      }

      rootPreviews[lowerTitle] = _buildPreviewFromPage(
        page,
        title: title,
        cleaned: cleaned,
        languageCode: languageCode,
        isCollection: analysis.isCollection,
        estimatedChapterCount: analysis.estimatedChapters,
      );
      slots.add((
        directKey: lowerTitle,
        parentKey: null,
        fallbackPreview: null,
      ));
    }

    final titlesToQuery = <String>[];
    final requestedLowerParents = <String>{};
    for (final entry in parentTitlesToResolve.entries) {
      if (!rootPreviews.containsKey(entry.key)) {
        titlesToQuery.add(entry.value);
        requestedLowerParents.add(entry.key);
      }
    }
    for (final entry in truncatedRootTitles.entries) {
      if (!parentTitlesToResolve.containsKey(entry.key)) {
        titlesToQuery.add(entry.value);
      }
    }

    final resolvedParents = <String, RemoteTextPreview>{};
    if (titlesToQuery.isNotEmpty) {
      final chunks = <List<String>>[];
      for (var i = 0; i < titlesToQuery.length; i += 5) {
        chunks.add(
          titlesToQuery.sublist(
            i,
            i + 5 > titlesToQuery.length ? titlesToQuery.length : i + 5,
          ),
        );
      }

      final responses = await Future.wait(
        chunks.map((chunk) async {
          try {
            return await dio.get<Map<String, dynamic>>(
              _endpoint,
              queryParameters: {
                'action': 'query',
                'titles': chunk.join('|'),
                'redirects': '1',
                'prop': 'extracts|info|pageprops|links',
                'ppprop': 'disambiguation',
                'exintro': '1',
                'exlimit': 'max',
                'exchars': '500',
                'explaintext': '1',
                'inprop': 'url',
                'plnamespace': '0',
                'pllimit': 'max',
                'format': 'json',
                'origin': '*',
              },
            );
          } catch (_) {
            return null;
          }
        }),
      );

      for (final resp in responses) {
        final rQuery = resp?.data?['query'] as Map<String, dynamic>?;
        final rPages = rQuery?['pages'] as Map<String, dynamic>?;
        if (rPages == null) continue;

        final redirectAliases = <String, List<String>>{};
        final redirectsList = rQuery?['redirects'] as List<dynamic>?;
        if (redirectsList != null) {
          for (final r in redirectsList) {
            if (r is Map<String, dynamic>) {
              final from = (r['from'] as String? ?? '').trim().toLowerCase();
              final to = (r['to'] as String? ?? '').trim().toLowerCase();
              if (from.isNotEmpty && to.isNotEmpty) {
                redirectAliases.putIfAbsent(to, () => []).add(from);
              }
            }
          }
        }

        for (final rawPage in rPages.values) {
          if (rawPage is! Map<String, dynamic>) continue;
          if (rawPage.containsKey('missing')) continue;
          final pageProps = rawPage['pageprops'] as Map<String, dynamic>?;
          if (pageProps != null && pageProps.containsKey('disambiguation')) {
            continue;
          }

          final title = (rawPage['title'] as String? ?? '').trim();
          if (title.isEmpty || _isUnwantedPage(title)) continue;
          final rawExtract = rawPage['extract'] as String? ?? '';
          final cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
          if (_isUnwantedExtract(cleaned)) continue;

          final analysis = _analyzeCollectionLinks(
            title: title,
            cleaned: cleaned,
            page: rawPage,
          );
          final lowerTitle = title.toLowerCase();

          if (truncatedRootTitles.containsKey(lowerTitle)) {
            if (analysis.isCollection) {
              rootPreviews[lowerTitle] = _buildPreviewFromPage(
                rawPage,
                title: title,
                cleaned: cleaned,
                languageCode: languageCode,
                isCollection: true,
                estimatedChapterCount: analysis.estimatedChapters,
              );
            }
            continue;
          }

          // Only promote parents that genuinely represent collections/books.
          if (!analysis.isCollection) continue;

          final preview = _buildPreviewFromPage(
            rawPage,
            title: title,
            cleaned: cleaned,
            languageCode: languageCode,
            isCollection: true,
            estimatedChapterCount: analysis.estimatedChapters,
          );
          if (requestedLowerParents.contains(lowerTitle)) {
            resolvedParents[lowerTitle] = preview;
          }
          for (final alias in redirectAliases[lowerTitle] ?? const <String>[]) {
            if (requestedLowerParents.contains(alias)) {
              resolvedParents[alias] = preview;
            }
          }
        }
      }
    }

    final results = <RemoteTextPreview>[];
    final seenUrls = <String>{};
    final seenTitles = <String>{};
    for (final slot in slots) {
      final preview = slot.directKey != null
          ? rootPreviews[slot.directKey!]
          : (rootPreviews[slot.parentKey!] ??
              resolvedParents[slot.parentKey!] ??
              slot.fallbackPreview);
      if (preview == null) continue;
      final lowerTitle = preview.title.toLowerCase();
      if (!seenUrls.add(preview.sourceUrl) || !seenTitles.add(lowerTitle)) {
        continue;
      }
      results.add(preview);
      if (results.length >= limit) break;
    }
    return results;
  }

  ({bool isCollection, int? estimatedChapters}) _analyzeCollectionLinks({
    required String title,
    required String cleaned,
    required Map<String, dynamic> page,
  }) {
    final links = page['links'] as List<dynamic>?;
    if (links == null || links.isEmpty) {
      return (isCollection: false, estimatedChapters: null);
    }

    final subpagePrefix = '${title.toLowerCase()}/';
    var subpageCount = 0;
    var totalLinks = 0;
    for (final link in links) {
      if (link is! Map<String, dynamic>) continue;
      final ns = link['ns'] as int? ?? 0;
      if (ns != 0) continue;
      final linkTitle = (link['title'] as String? ?? '').trim();
      if (linkTitle.isEmpty) continue;
      totalLinks++;
      if (linkTitle.toLowerCase().startsWith(subpagePrefix)) {
        subpageCount++;
      }
    }

    final isCollection =
        subpageCount >= 2 || (cleaned.isEmpty && totalLinks >= 10);
    final estimatedChapters =
        subpageCount >= 2 ? subpageCount : (isCollection ? totalLinks : null);
    return (isCollection: isCollection, estimatedChapters: estimatedChapters);
  }

  RemoteTextPreview _buildPreviewFromPage(
    Map<String, dynamic> page, {
    required String title,
    required String cleaned,
    required String languageCode,
    bool isCollection = false,
    int? estimatedChapterCount,
  }) {
    final excerpt = cleaned.isNotEmpty ? cleaned : config.description;
    final url = (page['fullurl'] as String?) ??
        '${config.baseUrl}/wiki/${Uri.encodeComponent(title.replaceAll(' ', '_'))}';

    return RemoteTextPreview(
      sourceId: id,
      sourceName: displayName,
      sourceUrl: url,
      languageCode: languageCode,
      title: title,
      excerpt: excerpt,
      license: licenseName,
      author: '$displayName Contributors',
      remoteId: page['pageid']?.toString(),
      isCollection: isCollection,
      estimatedChapterCount: estimatedChapterCount,
    );
  }

  List<RemoteTextPreview> _parsePages(
    Map<String, dynamic>? data, {
    required String languageCode,
  }) {
    final query = data?['query'] as Map<String, dynamic>?;
    final pagesMap = query?['pages'] as Map<String, dynamic>?;
    if (pagesMap == null || pagesMap.isEmpty) {
      return const [];
    }

    final pages = pagesMap.values.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) {
        final idxA = a['index'] as int? ?? 9999;
        final idxB = b['index'] as int? ?? 9999;
        return idxA.compareTo(idxB);
      });

    final results = <RemoteTextPreview>[];
    for (final page in pages) {
      if (page.containsKey('missing')) continue;
      final pageProps = page['pageprops'] as Map<String, dynamic>?;
      if (pageProps != null && pageProps.containsKey('disambiguation')) {
        continue;
      }

      final title = (page['title'] as String? ?? '').trim();
      if (title.isEmpty || _isUnwantedPage(title)) continue;

      final rawExtract = page['extract'] as String? ?? '';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(rawExtract);
      if (_isUnwantedExtract(cleaned)) continue;
      if (cleaned.length < 80 && !config.allowEmptyPreviewExtract) continue;

      final excerpt = cleaned.isNotEmpty ? cleaned : config.description;
      final url = (page['fullurl'] as String?) ??
          '${config.baseUrl}/wiki/${Uri.encodeComponent(title.replaceAll(' ', '_'))}';

      results.add(
        RemoteTextPreview(
          sourceId: id,
          sourceName: displayName,
          sourceUrl: url,
          languageCode: languageCode,
          title: title,
          excerpt: excerpt,
          license: licenseName,
          author: '$displayName Contributors',
          remoteId: page['pageid']?.toString(),
        ),
      );
    }
    return results;
  }

  static List<String> _extractSearchTokens(String text) {
    return _wordTokenRegex
        .allMatches(text.toLowerCase())
        .map((m) => m.group(0)!)
        .toList();
  }

  static bool _leafTitleMatchesQuery({
    required String parentTitle,
    required String leafTitle,
    required String query,
  }) {
    final queryWords = _extractSearchTokens(query);
    final leafWords = _extractSearchTokens(leafTitle);
    if (queryWords.isEmpty || leafWords.isEmpty) return false;
    if (leafWords.join(' ') == queryWords.join(' ')) return true;

    final significantQueryWords =
        queryWords.where((w) => w.length >= 3).toList();
    final targetWords =
        significantQueryWords.isNotEmpty ? significantQueryWords : queryWords;
    final leafWordSet = leafWords.toSet();
    final parentWordSet = _extractSearchTokens(parentTitle).toSet();
    return targetWords.any(
      (word) => leafWordSet.contains(word) && !parentWordSet.contains(word),
    );
  }

  static bool _isUnwantedPage(String title) {
    final lower = title.toLowerCase();
    return lower.contains('begriffsklärung') ||
        lower.contains('(disambiguation)') ||
        lower.contains('(rozcestník)') ||
        lower.contains('(homonymie)') ||
        lower.startsWith('liste der ') ||
        lower.startsWith('list of ') ||
        lower.startsWith('seznam ') ||
        lower.startsWith('liste de ') ||
        lower.startsWith('liste des ') ||
        lower.startsWith("liste d'") ||
        lower.startsWith('liste d’');
  }

  static bool _isUnwantedExtract(String cleaned) {
    final lower = cleaned.toLowerCase();
    return lower.startsWith('english-language translations of ') ||
        lower.contains('may refer to:') ||
        lower.contains('peut faire référence à') ||
        lower.contains('désigne notamment');
  }
}
