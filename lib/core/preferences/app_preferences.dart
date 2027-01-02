import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/exercise_config.dart';
import '../config/supported_languages.dart';
import '../database/database_seeder.dart';
import '../theme/app_theme.dart';

class AppPreferencesState {
  const AppPreferencesState({
    required this.hasCompletedOnboarding,
    required this.uiLocaleCode,
    required this.targetLanguageCode,
    required this.preferredCefrLevel,
    required this.readingThemeMode,
    required this.fontScale,
    this.paragraphsPerPart = 3,
    this.exerciseMode = ExerciseMode.simple,
    this.advancedEnabledExercises = ExerciseType.allExercises,
    this.deletedStarterTextKeys = const {},
  });

  final bool hasCompletedOnboarding;
  final String uiLocaleCode;
  final String targetLanguageCode;
  final String preferredCefrLevel;
  final ReadingThemeMode readingThemeMode;
  final double fontScale;
  final int paragraphsPerPart;
  final ExerciseMode exerciseMode;
  final Set<ExerciseType> advancedEnabledExercises;
  final Set<String> deletedStarterTextKeys;

  Locale get uiLocale => Locale(uiLocaleCode);

  Set<ExerciseType> get activeExerciseTypes =>
      exerciseMode == ExerciseMode.simple
          ? ExerciseType.simpleDefaults
          : (advancedEnabledExercises.isEmpty
              ? ExerciseType.allExercises
              : advancedEnabledExercises);

  List<ExerciseType> get activeExerciseTypeList {
    final active = activeExerciseTypes;
    return ExerciseType.values.where(active.contains).toList();
  }

  Map<String, dynamic> toBackupMap() => {
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'uiLocaleCode': uiLocaleCode,
        'targetLanguageCode': targetLanguageCode,
        'preferredCefrLevel': preferredCefrLevel,
        'readingThemeMode': readingThemeMode.name,
        'fontScale': fontScale,
        'paragraphsPerPart': paragraphsPerPart,
        'exerciseMode': exerciseMode.name,
        'advancedEnabledExercises':
            advancedEnabledExercises.map((e) => e.name).toList(),
        'deletedStarterTextKeys': deletedStarterTextKeys.toList()..sort(),
      };

  AppPreferencesState copyWith({
    bool? hasCompletedOnboarding,
    String? uiLocaleCode,
    String? targetLanguageCode,
    String? preferredCefrLevel,
    ReadingThemeMode? readingThemeMode,
    double? fontScale,
    int? paragraphsPerPart,
    ExerciseMode? exerciseMode,
    Set<ExerciseType>? advancedEnabledExercises,
    Set<String>? deletedStarterTextKeys,
  }) {
    return AppPreferencesState(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      uiLocaleCode: uiLocaleCode ?? this.uiLocaleCode,
      targetLanguageCode: targetLanguageCode ?? this.targetLanguageCode,
      preferredCefrLevel: preferredCefrLevel ?? this.preferredCefrLevel,
      readingThemeMode: readingThemeMode ?? this.readingThemeMode,
      fontScale: fontScale ?? this.fontScale,
      paragraphsPerPart: paragraphsPerPart ?? this.paragraphsPerPart,
      exerciseMode: exerciseMode ?? this.exerciseMode,
      advancedEnabledExercises:
          advancedEnabledExercises ?? this.advancedEnabledExercises,
      deletedStarterTextKeys:
          deletedStarterTextKeys ?? this.deletedStarterTextKeys,
    );
  }
}

class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  static const _kOnboarding = 'has_completed_onboarding';
  static const _kUiLocale = 'ui_locale_code';
  static const _kTargetLang = 'target_language_code';
  static const _kCefrLevel = 'preferred_cefr_level';
  static const _kThemeMode = 'reading_theme_mode';
  static const _kFontScale = 'font_scale';
  static const _kParagraphsPerPart = 'paragraphs_per_part';
  static const _kExerciseMode = 'exercise_mode';
  static const _kAdvancedExercises = 'advanced_enabled_exercises';
  static const _kDeletedStarterTextKeys = 'deleted_starter_text_keys';

  static Set<String> readDeletedStarterTextKeys(SharedPreferences prefs) {
    final raw = prefs.getStringList(_kDeletedStarterTextKeys);
    if (raw == null || raw.isEmpty) return const {};
    return Set.unmodifiable(
      raw.map((k) => k.trim()).where((k) => k.isNotEmpty),
    );
  }

  static final Map<String, ExerciseType> _exerciseByName = {
    for (final t in ExerciseType.values) t.name: t,
  };

  static Set<ExerciseType> _parseExerciseSet(List<String>? raw) {
    if (raw == null) return ExerciseType.allExercises;
    final parsed = <ExerciseType>{};
    for (final name in raw) {
      final type = _exerciseByName[name];
      if (type != null) parsed.add(type);
    }
    return parsed.isEmpty ? ExerciseType.allExercises : parsed;
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppPreferencesState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawParagraphs = prefs.getInt(_kParagraphsPerPart);
    return AppPreferencesState(
      hasCompletedOnboarding: prefs.getBool(_kOnboarding) ?? false,
      uiLocaleCode: prefs.getString(_kUiLocale) ?? 'en',
      targetLanguageCode: prefs.getString(_kTargetLang) ?? 'de',
      preferredCefrLevel: prefs.getString(_kCefrLevel) ?? 'b1',
      readingThemeMode: ReadingThemeMode.fromStorage(prefs.getString(_kThemeMode)),
      fontScale: (prefs.getDouble(_kFontScale) ?? 1.0).clamp(0.85, 1.4),
      paragraphsPerPart:
          (rawParagraphs != null && rawParagraphs >= 0 && rawParagraphs <= 20)
              ? rawParagraphs
              : 3,
      exerciseMode: ExerciseMode.fromName(prefs.getString(_kExerciseMode)),
      advancedEnabledExercises:
          _parseExerciseSet(prefs.getStringList(_kAdvancedExercises)),
      deletedStarterTextKeys: readDeletedStarterTextKeys(prefs),
    );
  }

  Future<void> markStarterTextDeleted(
    String languageCode,
    String sourceUrl,
  ) async {
    final key = DatabaseSeeder.starterTextKey(languageCode, sourceUrl);
    if (key.isEmpty || state.deletedStarterTextKeys.contains(key)) return;
    final next = Set<String>.from(state.deletedStarterTextKeys)..add(key);
    final sorted = next.toList()..sort();
    await _prefs.setStringList(_kDeletedStarterTextKeys, sorted);
    state = state.copyWith(deletedStarterTextKeys: Set.unmodifiable(next));
  }

  Future<void> completeOnboarding({
    required String uiLocaleCode,
    required String targetLanguageCode,
    required String cefrLevel,
    ExerciseMode exerciseMode = ExerciseMode.simple,
  }) async {
    await _prefs.setBool(_kOnboarding, true);
    await _prefs.setString(_kUiLocale, uiLocaleCode);
    await _prefs.setString(_kTargetLang, targetLanguageCode);
    await _prefs.setString(_kCefrLevel, cefrLevel);
    await _prefs.setString(_kExerciseMode, exerciseMode.name);
    state = state.copyWith(
      hasCompletedOnboarding: true,
      uiLocaleCode: uiLocaleCode,
      targetLanguageCode: targetLanguageCode,
      preferredCefrLevel: cefrLevel,
      exerciseMode: exerciseMode,
    );
  }

  Future<void> setUiLocale(String code) async {
    await _prefs.setString(_kUiLocale, code);
    state = state.copyWith(uiLocaleCode: code);
  }

  Future<void> setTargetLanguage(String code) async {
    await _prefs.setString(_kTargetLang, code);
    state = state.copyWith(targetLanguageCode: code);
  }

  Future<void> setPreferredCefrLevel(String level) async {
    await _prefs.setString(_kCefrLevel, level);
    state = state.copyWith(preferredCefrLevel: level);
  }

  Future<void> setReadingThemeMode(ReadingThemeMode mode) async {
    await _prefs.setString(_kThemeMode, mode.name);
    state = state.copyWith(readingThemeMode: mode);
  }

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.4);
    state = state.copyWith(fontScale: clamped);
    await _prefs.setDouble(_kFontScale, clamped);
  }

  Future<void> setParagraphsPerPart(int value) async {
    final clamped = value.clamp(0, 20);
    await _prefs.setInt(_kParagraphsPerPart, clamped);
    state = state.copyWith(paragraphsPerPart: clamped);
  }

  Future<void> setExerciseMode(ExerciseMode mode) async {
    await _prefs.setString(_kExerciseMode, mode.name);
    state = state.copyWith(exerciseMode: mode);
  }

  Future<void> setAdvancedExerciseEnabled(
    ExerciseType type,
    bool enabled,
  ) async {
    final next = Set<ExerciseType>.from(state.advancedEnabledExercises);
    if (enabled) {
      next.add(type);
    } else {
      if (next.length <= 1 && next.contains(type)) return;
      next.remove(type);
    }
    final orderedNames = ExerciseType.values
        .where(next.contains)
        .map((e) => e.name)
        .toList();
    await _prefs.setStringList(_kAdvancedExercises, orderedNames);
    state = state.copyWith(advancedEnabledExercises: Set.unmodifiable(next));
  }

  Future<void> restoreFromBackupMap(Map<String, dynamic> data) async {
    final hasOnboarded = data['hasCompletedOnboarding'] is bool
        ? data['hasCompletedOnboarding'] as bool
        : state.hasCompletedOnboarding;

    final rawUi = data['uiLocaleCode'] as String?;
    final uiLocale =
        (rawUi != null && SupportedLanguages.uiLocaleCodes.contains(rawUi))
            ? rawUi
            : state.uiLocaleCode;

    final rawTarget = (data['targetLanguageCode'] as String?)?.trim();
    final targetLang = (rawTarget != null && rawTarget.isNotEmpty)
        ? rawTarget
        : state.targetLanguageCode;

    final rawCefr = (data['preferredCefrLevel'] as String?)?.toLowerCase();
    const validCefr = {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'};
    final cefr = (rawCefr != null && validCefr.contains(rawCefr))
        ? rawCefr
        : state.preferredCefrLevel;

    final themeMode = data['readingThemeMode'] is String
        ? ReadingThemeMode.fromStorage(data['readingThemeMode'] as String)
        : state.readingThemeMode;

    final fontScale = data['fontScale'] is num
        ? (data['fontScale'] as num).toDouble().clamp(0.85, 1.4)
        : state.fontScale;

    final paragraphsPerPart = data['paragraphsPerPart'] is num
        ? (data['paragraphsPerPart'] as num).toInt().clamp(0, 20)
        : state.paragraphsPerPart;

    final exerciseMode = data['exerciseMode'] is String
        ? ExerciseMode.fromName(data['exerciseMode'] as String)
        : state.exerciseMode;

    final advancedExercises = data['advancedEnabledExercises'] is List
        ? _parseExerciseSet(
            (data['advancedEnabledExercises'] as List)
                .whereType<String>()
                .toList(),
          )
        : state.advancedEnabledExercises;

    final deletedStarterKeys = data['deletedStarterTextKeys'] is List
        ? Set<String>.unmodifiable(
            (data['deletedStarterTextKeys'] as List)
                .whereType<String>()
                .map((k) => k.trim())
                .where((k) => k.isNotEmpty),
          )
        : state.deletedStarterTextKeys;

    final orderedAdvancedNames = ExerciseType.values
        .where(advancedExercises.contains)
        .map((e) => e.name)
        .toList();
    final sortedDeletedStarterKeys = deletedStarterKeys.toList()..sort();

    await _prefs.setBool(_kOnboarding, hasOnboarded);
    await _prefs.setString(_kUiLocale, uiLocale);
    await _prefs.setString(_kTargetLang, targetLang);
    await _prefs.setString(_kCefrLevel, cefr);
    await _prefs.setString(_kThemeMode, themeMode.name);
    await _prefs.setDouble(_kFontScale, fontScale);
    await _prefs.setInt(_kParagraphsPerPart, paragraphsPerPart);
    await _prefs.setString(_kExerciseMode, exerciseMode.name);
    await _prefs.setStringList(_kAdvancedExercises, orderedAdvancedNames);
    await _prefs.setStringList(
      _kDeletedStarterTextKeys,
      sortedDeletedStarterKeys,
    );

    state = AppPreferencesState(
      hasCompletedOnboarding: hasOnboarded,
      uiLocaleCode: uiLocale,
      targetLanguageCode: targetLang,
      preferredCefrLevel: cefr,
      readingThemeMode: themeMode,
      fontScale: fontScale,
      paragraphsPerPart: paragraphsPerPart,
      exerciseMode: exerciseMode,
      advancedEnabledExercises: Set.unmodifiable(advancedExercises),
      deletedStarterTextKeys: deletedStarterKeys,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Must be overridden in main()'),
);

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
  AppPreferencesNotifier.new,
);
