import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/features/share/data/share_repository.dart';

void main() {
  late AppDatabase db;
  late ShareRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
    repo = ShareRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ShareRepository', () {
    test('exports and imports single exercise with config preserved', () async {
      final originalId = await db.insertUserText(
        languageCode: 'de',
        title: 'Im Park',
        body: 'Der Mann geht durch den Park.\n\nDie Voegel singen.',
        cefrLevel: 'a2',
        wordCount: 9,
      );
      await db.updateTextSettings(
        textId: originalId,
        defaultExerciseType: 'prepositions',
        defaultInputMode: 'wordBank',
        defaultDensity: 'full',
        defaultParagraphsPerPart: 1,
        defaultInstantFeedback: false,
        defaultCaseSensitive: true,
      );

      final exported = await repo.buildExercisePayload(textId: originalId);
      expect(exported.title, 'Im Park');
      expect(exported.config?.exerciseType, 'prepositions');
      expect(exported.config?.inputMode, 'wordBank');
      expect(exported.config?.density, 'full');
      expect(exported.config?.paragraphsPerPart, 1);
      expect(exported.config?.instantFeedback, isFalse);
      expect(exported.config?.caseSensitive, isTrue);

      final importedId = await repo.importExercise(exported);
      expect(importedId, isNot(originalId));

      final imported = await db.getTextById(importedId);
      expect(imported, isNotNull);
      expect(imported!.sourceType, 'shared');
      expect(imported.defaultExerciseType, 'prepositions');
      expect(imported.defaultInputMode, 'wordBank');
      expect(imported.defaultDensity, 'full');
      expect(imported.defaultParagraphsPerPart, 1);
      expect(imported.defaultInstantFeedback, isFalse);
      expect(imported.defaultCaseSensitive, isTrue);
    });

    test('exports and imports collection with chapters and configs', () async {
      final collectionId = await db.createUserCollection(
        languageCode: 'de',
        title: 'My Stories',
        description: 'Two short stories',
      );
      await db.updateCollectionSettings(
        collectionId: collectionId,
        defaultExerciseType: 'articles',
        defaultInputMode: 'typeIn',
        defaultDensity: 'light',
        defaultParagraphsPerPart: 2,
        defaultInstantFeedback: true,
        defaultCaseSensitive: false,
      );
      final t1 = await db.insertUserText(
        languageCode: 'de',
        title: 'Story 1',
        body: 'Der Hund laeuft schnell.',
        cefrLevel: 'a1',
        wordCount: 4,
      );
      await db.addExistingTextToCollection(
        collectionId: collectionId,
        textId: t1,
      );
      await db.updateTextSettings(
        textId: t1,
        defaultExerciseType: 'cTest',
      );

      final exported = await repo.buildCollectionPayload(
        collectionId: collectionId,
      );
      expect(exported.title, 'My Stories');
      expect(exported.config?.exerciseType, 'articles');
      expect(exported.config?.inputMode, 'typeIn');
      expect(exported.items, hasLength(1));
      expect(exported.items.single.title, 'Story 1');
      expect(exported.items.single.config?.exerciseType, 'cTest');

      final importedCollectionId = await repo.importCollection(exported);
      expect(importedCollectionId, isNot(collectionId));

      final importedDetail =
          await db.watchCollectionDetail(importedCollectionId).first;
      expect(importedDetail, isNotNull);
      expect(importedDetail!.collection.sourceType, 'shared');
      expect(importedDetail.collection.defaultExerciseType, 'articles');
      expect(importedDetail.collection.defaultInputMode, 'typeIn');
      expect(importedDetail.chapters, hasLength(1));
      expect(importedDetail.chapters.single.isDownloaded, isTrue);
      expect(
        importedDetail.chapters.single.textEntry!.defaultExerciseType,
        'cTest',
      );
    });
  });
}
