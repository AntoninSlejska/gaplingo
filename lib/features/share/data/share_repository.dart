import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../domain/share_payload.dart';

class ShareRepository {
  ShareRepository(this._db);

  final AppDatabase _db;

  Future<SharedExercisePayload> buildExercisePayload({
    required int textId,
    SharedExerciseConfig? overrideConfig,
  }) async {
    final text = await _db.getTextById(textId);
    if (text == null) {
      throw StateError('Text $textId not found.');
    }

    CollectionEntry? parentCollection;
    if (text.collectionId != null) {
      parentCollection = await _db.getCollectionById(text.collectionId!);
    }

    final defaultConfig = SharedExerciseConfig(
      exerciseType:
          text.defaultExerciseType ?? parentCollection?.defaultExerciseType,
      inputMode: text.defaultInputMode ?? parentCollection?.defaultInputMode,
      density: text.defaultDensity ?? parentCollection?.defaultDensity,
      paragraphsPerPart: text.defaultParagraphsPerPart ??
          parentCollection?.defaultParagraphsPerPart,
      instantFeedback: text.defaultInstantFeedback ??
          parentCollection?.defaultInstantFeedback,
      caseSensitive:
          text.defaultCaseSensitive ?? parentCollection?.defaultCaseSensitive,
    );

    final effectiveConfig = overrideConfig ?? defaultConfig;

    return SharedExercisePayload(
      languageCode: text.languageCode,
      title: text.title,
      body: text.body,
      cefrLevel: text.cefrLevel,
      author: text.author,
      license: text.license,
      sourceName: text.sourceName,
      sourceUrl: text.sourceUrl,
      config: effectiveConfig.isEmpty ? null : effectiveConfig,
    );
  }

  Future<SharedCollectionPayload> buildCollectionPayload({
    required int collectionId,
  }) async {
    final detail = await _db.watchCollectionDetail(collectionId).first;
    if (detail == null) {
      throw StateError('Collection $collectionId not found.');
    }

    final collection = detail.collection;
    final collectionConfig = SharedExerciseConfig(
      exerciseType: collection.defaultExerciseType,
      inputMode: collection.defaultInputMode,
      density: collection.defaultDensity,
      paragraphsPerPart: collection.defaultParagraphsPerPart,
      instantFeedback: collection.defaultInstantFeedback,
      caseSensitive: collection.defaultCaseSensitive,
    );

    final items = <SharedCollectionItem>[];
    for (final ch in detail.chapters) {
      final text = ch.textEntry;
      final itemConfig = text == null
          ? null
          : SharedExerciseConfig(
              exerciseType: text.defaultExerciseType,
              inputMode: text.defaultInputMode,
              density: text.defaultDensity,
              paragraphsPerPart: text.defaultParagraphsPerPart,
              instantFeedback: text.defaultInstantFeedback,
              caseSensitive: text.defaultCaseSensitive,
            );
      items.add(
        SharedCollectionItem(
          chapterOrder: ch.chapter.chapterOrder,
          title: text?.title ?? ch.chapter.title,
          body: text?.body,
          cefrLevel: text?.cefrLevel,
          author: text?.author,
          license: text?.license,
          sourceName: text?.sourceName,
          sourceUrl: text?.sourceUrl ?? ch.chapter.sourceUrl,
          config: (itemConfig != null && !itemConfig.isEmpty) ? itemConfig : null,
        ),
      );
    }

    return SharedCollectionPayload(
      languageCode: collection.languageCode,
      title: collection.title,
      description: collection.description,
      author: collection.author,
      license: collection.license,
      sourceName: collection.sourceName,
      sourceUrl: collection.sourceUrl,
      config: collectionConfig.isEmpty ? null : collectionConfig,
      items: items,
    );
  }

  Future<int> importExercise(
    SharedExercisePayload payload, {
    LanguagePack? pack,
  }) {
    final body = payload.body.trim();
    final cefr = _normalizeCefr(
      payload.cefrLevel,
      body: body,
      pack: pack,
    );
    final wordCount = UnicodeTokenizer.countWords(body);

    return _db.saveSharedText(
      languageCode: payload.languageCode,
      title: payload.title,
      body: body,
      cefrLevel: cefr,
      wordCount: wordCount,
      sourceName: payload.sourceName,
      sourceUrl: payload.sourceUrl,
      author: payload.author,
      license: payload.license,
      defaultExerciseType: payload.config?.exerciseType,
      defaultInputMode: payload.config?.inputMode,
      defaultDensity: payload.config?.density,
      defaultParagraphsPerPart: payload.config?.paragraphsPerPart,
      defaultInstantFeedback: payload.config?.instantFeedback,
      defaultCaseSensitive: payload.config?.caseSensitive,
    );
  }

  Future<int> importCollection(
    SharedCollectionPayload payload, {
    LanguagePack? pack,
  }) {
    final mappedItems = payload.items.map((item) {
      final body = item.body?.trim();
      final hasBody = body != null && body.isNotEmpty;
      final cefr = hasBody
          ? _normalizeCefr(item.cefrLevel, body: body, pack: pack)
          : null;
      final wordCount = hasBody ? UnicodeTokenizer.countWords(body) : 0;

      return (
        chapterOrder: item.chapterOrder,
        title: item.title,
        body: body,
        cefrLevel: cefr,
        wordCount: wordCount,
        sourceName: item.sourceName,
        sourceUrl: item.sourceUrl,
        author: item.author,
        license: item.license,
        defaultExerciseType: item.config?.exerciseType,
        defaultInputMode: item.config?.inputMode,
        defaultDensity: item.config?.density,
        defaultParagraphsPerPart: item.config?.paragraphsPerPart,
        defaultInstantFeedback: item.config?.instantFeedback,
        defaultCaseSensitive: item.config?.caseSensitive,
      );
    }).toList();

    return _db.saveSharedCollection(
      languageCode: payload.languageCode,
      title: payload.title,
      description: payload.description,
      sourceName: payload.sourceName,
      sourceUrl: payload.sourceUrl,
      author: payload.author,
      license: payload.license,
      defaultExerciseType: payload.config?.exerciseType,
      defaultInputMode: payload.config?.inputMode,
      defaultDensity: payload.config?.density,
      defaultParagraphsPerPart: payload.config?.paragraphsPerPart,
      defaultInstantFeedback: payload.config?.instantFeedback,
      defaultCaseSensitive: payload.config?.caseSensitive,
      items: mappedItems,
    );
  }

  String _normalizeCefr(
    String? raw, {
    required String body,
    LanguagePack? pack,
  }) {
    if (raw != null && raw.trim().length == 2) {
      final lower = raw.trim().toLowerCase();
      if (CefrLevel.values.any((l) => l.name == lower)) {
        return lower;
      }
    }
    return ReadabilityEstimator.estimateCefr(
      body,
      metric: pack?.readabilityMetric ?? 'lix',
      abbreviations: pack?.abbreviations ?? const [],
    ).name;
  }
}

final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  return ShareRepository(ref.watch(appDatabaseProvider));
});
