import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  });

  final bool hasCompletedOnboarding;
  final String uiLocaleCode;
  final String targetLanguageCode;
  final String preferredCefrLevel;
  final ReadingThemeMode readingThemeMode;
  final double fontScale;
  final int paragraphsPerPart;

  Locale get uiLocale => Locale(uiLocaleCode);

  Map<String, dynamic> toBackupMap() => {
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'uiLocaleCode': uiLocaleCode,
        'targetLanguageCode': targetLanguageCode,
        'preferredCefrLevel': preferredCefrLevel,
        'readingThemeMode': readingThemeMode.name,
        'fontScale': fontScale,
        'paragraphsPerPart': paragraphsPerPart,
      };

  AppPreferencesState copyWith({
    bool? hasCompletedOnboarding,
    String? uiLocaleCode,
    String? targetLanguageCode,
    String? preferredCefrLevel,
    ReadingThemeMode? readingThemeMode,
    double? fontScale,
    int? paragraphsPerPart,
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
    );
  }

  Future<void> completeOnboarding({
    required String uiLocaleCode,
    required String targetLanguageCode,
    required String cefrLevel,
  }) async {
    await _prefs.setBool(_kOnboarding, true);
    await _prefs.setString(_kUiLocale, uiLocaleCode);
    await _prefs.setString(_kTargetLang, targetLanguageCode);
    await _prefs.setString(_kCefrLevel, cefrLevel);
    state = state.copyWith(
      hasCompletedOnboarding: true,
      uiLocaleCode: uiLocaleCode,
      targetLanguageCode: targetLanguageCode,
      preferredCefrLevel: cefrLevel,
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
    await _prefs.setDouble(_kFontScale, clamped);
    state = state.copyWith(fontScale: clamped);
  }

  Future<void> setParagraphsPerPart(int value) async {
    final clamped = value.clamp(0, 20);
    await _prefs.setInt(_kParagraphsPerPart, clamped);
    state = state.copyWith(paragraphsPerPart: clamped);
  }

  Future<void> restoreFromBackupMap(Map<String, dynamic> data) async {
    final hasOnboarded = data['hasCompletedOnboarding'] is bool
        ? data['hasCompletedOnboarding'] as bool
        : state.hasCompletedOnboarding;

    final rawUi = data['uiLocaleCode'] as String?;
    final uiLocale = (rawUi == 'en' || rawUi == 'de') ? rawUi! : state.uiLocaleCode;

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

    await _prefs.setBool(_kOnboarding, hasOnboarded);
    await _prefs.setString(_kUiLocale, uiLocale);
    await _prefs.setString(_kTargetLang, targetLang);
    await _prefs.setString(_kCefrLevel, cefr);
    await _prefs.setString(_kThemeMode, themeMode.name);
    await _prefs.setDouble(_kFontScale, fontScale);
    await _prefs.setInt(_kParagraphsPerPart, paragraphsPerPart);

    state = AppPreferencesState(
      hasCompletedOnboarding: hasOnboarded,
      uiLocaleCode: uiLocale,
      targetLanguageCode: targetLang,
      preferredCefrLevel: cefr,
      readingThemeMode: themeMode,
      fontScale: fontScale,
      paragraphsPerPart: paragraphsPerPart,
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
