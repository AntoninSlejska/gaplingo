enum ExerciseType {
  articles,
  prepositions,
  missingWords,
  paragraphOrder,
  wordOrder;

  static ExerciseType fromName(String? value) {
    return ExerciseType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExerciseType.articles,
    );
  }

  bool get supportsInputModes =>
      this == ExerciseType.articles || this == ExerciseType.prepositions;

  bool get isCloze =>
      this == ExerciseType.articles ||
      this == ExerciseType.prepositions ||
      this == ExerciseType.missingWords;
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
