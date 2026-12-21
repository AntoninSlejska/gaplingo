import 'package:drift/drift.dart';

class Languages extends Table {
  TextColumn get code => text().withLength(min: 2, max: 10)();
  TextColumn get nativeName => text()();
  TextColumn get englishName => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {code};
}

@DataClassName('CollectionEntry')
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get languageCode => text().references(Languages, #code)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get sourceType => text()();
  TextColumn get sourceName => text()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get license => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get defaultExerciseType => text().nullable()();
  TextColumn get defaultInputMode => text().nullable()();
  TextColumn get defaultDensity => text().nullable()();
  IntColumn get defaultParagraphsPerPart => integer().nullable()();
  BoolColumn get defaultInstantFeedback => boolean().nullable()();
  BoolColumn get defaultCaseSensitive => boolean().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastPracticedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {languageCode, sourceUrl},
      ];
}

@DataClassName('TextEntry')
class Texts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get languageCode => text().references(Languages, #code)();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get cefrLevel => text().withLength(min: 2, max: 2)();
  IntColumn get wordCount => integer()();
  TextColumn get sourceType => text()();
  TextColumn get sourceName => text()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get license => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get collectionId => integer()
      .nullable()
      .references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterOrder => integer().nullable()();
  TextColumn get defaultExerciseType => text().nullable()();
  TextColumn get defaultInputMode => text().nullable()();
  TextColumn get defaultDensity => text().nullable()();
  IntColumn get defaultParagraphsPerPart => integer().nullable()();
  BoolColumn get defaultInstantFeedback => boolean().nullable()();
  BoolColumn get defaultCaseSensitive => boolean().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastPracticedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {languageCode, sourceUrl},
      ];
}

@DataClassName('CollectionChapter')
class CollectionChapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterOrder => integer()();
  TextColumn get title => text()();
  TextColumn get sourceUrl => text().nullable()();
  IntColumn get textId =>
      integer().nullable().references(Texts, #id, onDelete: KeyAction.setNull)();
}

class TestSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get textId =>
      integer().references(Texts, #id, onDelete: KeyAction.cascade)();
  TextColumn get languageCode => text()();
  TextColumn get exerciseType => text()();
  TextColumn get inputMode => text()();
  TextColumn get density => text()();
  TextColumn get cefrLevel => text().withLength(min: 2, max: 2)();
  TextColumn get status => text()();
  IntColumn get totalItems => integer()();
  IntColumn get correctFirstTry => integer()();
  IntColumn get correctFinal => integer()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();
  TextColumn get snapshotJson => text()();
  DateTimeColumn get startedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

class AttemptItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(TestSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemIndex => integer()();
  TextColumn get expectedAnswer => text()();
  TextColumn get userAnswer => text()();
  BoolColumn get isCorrect => boolean()();
  BoolColumn get usedHint => boolean().withDefault(const Constant(false))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(1))();
}

@DataClassName('DictionaryWord')
class DictionaryWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get languageCode => text().references(Languages, #code)();
  TextColumn get headword => text()();
  TextColumn get normalizedWord => text()();
  TextColumn get partOfSpeech => text().nullable()();
  TextColumn get ipa => text().nullable()();
  TextColumn get primaryDefinition => text()();
  TextColumn get personalNote => text().nullable()();
  TextColumn get wiktionaryEdition => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get sectionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get audioUrlsJson => text().withDefault(const Constant('[]'))();
  IntColumn get sourceTextId =>
      integer().nullable().references(Texts, #id, onDelete: KeyAction.setNull)();
  TextColumn get contextSentence => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get incorrectCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {languageCode, normalizedWord},
      ];
}
