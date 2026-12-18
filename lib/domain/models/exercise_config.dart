enum ExerciseMode {
  simple,
  advanced;

  static ExerciseMode fromName(String? value) {
    return ExerciseMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExerciseMode.simple,
    );
  }
}

enum ExerciseType {
  articles,
  prepositions,
  conjunctions,
  auxiliaries,
  missingWords,
  cTest,
  paragraphOrder,
  sentenceOrder,
  wordOrder;

  static const Set<ExerciseType> simpleDefaults = {
    ExerciseType.articles,
    ExerciseType.prepositions,
    ExerciseType.missingWords,
    ExerciseType.wordOrder,
  };

  static const Set<ExerciseType> allExercises = {
    ExerciseType.articles,
    ExerciseType.prepositions,
    ExerciseType.conjunctions,
    ExerciseType.auxiliaries,
    ExerciseType.missingWords,
    ExerciseType.cTest,
    ExerciseType.paragraphOrder,
    ExerciseType.sentenceOrder,
    ExerciseType.wordOrder,
  };

  static ExerciseType fromName(String? value) {
    return ExerciseType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExerciseType.articles,
    );
  }

  String? get wordlistKey => switch (this) {
        ExerciseType.articles => 'articles',
        ExerciseType.prepositions => 'prepositions',
        ExerciseType.conjunctions => 'conjunctions',
        ExerciseType.auxiliaries => 'auxiliaries',
        _ => null,
      };

  bool get supportsInputModes => wordlistKey != null;

  bool get isCloze =>
      wordlistKey != null ||
      this == ExerciseType.missingWords ||
      this == ExerciseType.cTest;
}

enum ClozeInputMode {
  multipleChoice,
  wordBank,
  typeIn;

  static ClozeInputMode fromName(String? value) {
    return ClozeInputMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ClozeInputMode.multipleChoice,
    );
  }
}

enum GapDensity {
  light,
  standard,
  full;

  static GapDensity fromName(String? value) {
    return GapDensity.values.firstWhere(
      (e) => e.name == value,
      orElse: () => GapDensity.standard,
    );
  }
}

class ExerciseConfig {
  const ExerciseConfig({
    required this.type,
    this.inputMode = ClozeInputMode.multipleChoice,
    this.density = GapDensity.standard,
    this.caseSensitive = false,
    this.instantFeedback = true,
    this.partIndex = 0,
  });

  final ExerciseType type;
  final ClozeInputMode inputMode;
  final GapDensity density;
  final bool caseSensitive;
  final bool instantFeedback;
  final int partIndex;

  ClozeInputMode get effectiveInputMode {
    if (type == ExerciseType.missingWords) return ClozeInputMode.wordBank;
    if (type == ExerciseType.cTest) return ClozeInputMode.typeIn;
    return inputMode;
  }

  ExerciseConfig copyWith({
    ExerciseType? type,
    ClozeInputMode? inputMode,
    GapDensity? density,
    bool? caseSensitive,
    bool? instantFeedback,
    int? partIndex,
  }) {
    return ExerciseConfig(
      type: type ?? this.type,
      inputMode: inputMode ?? this.inputMode,
      density: density ?? this.density,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      instantFeedback: instantFeedback ?? this.instantFeedback,
      partIndex: partIndex ?? this.partIndex,
    );
  }
}
