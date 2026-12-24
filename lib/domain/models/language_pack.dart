import 'dart:convert';
import 'package:material_ui/material_ui.dart';

import 'exercise_config.dart';

enum CefrLevel {
  a1,
  a2,
  b1,
  b2,
  c1,
  c2;

  String get label => name.toUpperCase();

  static CefrLevel fromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    return CefrLevel.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => CefrLevel.b1,
    );
  }

  Color badgeColor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (this) {
      CefrLevel.a1 => isDark ? const Color(0xFF2E7D32) : const Color(0xFF2E7D32),
      CefrLevel.a2 => isDark ? const Color(0xFF00838F) : const Color(0xFF00838F),
      CefrLevel.b1 => isDark ? const Color(0xFF1565C0) : const Color(0xFF1565C0),
      CefrLevel.b2 => isDark ? const Color(0xFF6A1B9A) : const Color(0xFF6A1B9A),
      CefrLevel.c1 => isDark ? const Color(0xFFEF6C00) : const Color(0xFFD84315),
      CefrLevel.c2 => isDark ? const Color(0xFFC62828) : const Color(0xFFB71C1C),
    };
  }
}

class LanguageSourceConfig {
  const LanguageSourceConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.license,
    required this.baseUrl,
    this.adapterType = 'mediawiki',
    this.apiPath = '/w/api.php',
    this.featuredCategory,
    this.allowEmptyPreviewExtract = false,
    this.preferHtmlParse = false,
  });

  factory LanguageSourceConfig.fromJson(Map<String, dynamic> json) {
    return LanguageSourceConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      license: json['license'] as String,
      baseUrl: json['baseUrl'] as String,
      adapterType: json['adapterType'] as String? ?? 'mediawiki',
      apiPath: json['apiPath'] as String? ?? '/w/api.php',
      featuredCategory: json['featuredCategory'] as String?,
      allowEmptyPreviewExtract:
          json['allowEmptyPreviewExtract'] as bool? ?? false,
      preferHtmlParse: json['preferHtmlParse'] as bool? ?? false,
    );
  }

  final String id;
  final String name;
  final String description;
  final String license;
  final String baseUrl;
  final String adapterType;
  final String apiPath;
  final String? featuredCategory;
  final bool allowEmptyPreviewExtract;
  final bool preferHtmlParse;
}

class LanguagePack {
  const LanguagePack({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.textDirection,
    required this.quickChars,
    required this.readabilityMetric,
    required this.abbreviations,
    required this.wordlists,
    this.confusionGroups = const {},
    required this.sources,
  });

  factory LanguagePack.fromJsonString(String rawJson) {
    return LanguagePack.fromJson(jsonDecode(rawJson) as Map<String, dynamic>);
  }

  factory LanguagePack.fromJson(Map<String, dynamic> json) {
    final rawLists = json['wordlists'] as Map<String, dynamic>? ?? const {};
    final parsedLists = <String, Set<String>>{};
    for (final entry in rawLists.entries) {
      final list = (entry.value as List<dynamic>)
          .map((e) => (e as String).toLowerCase())
          .toSet();
      parsedLists[entry.key] = list;
    }

    final rawGroups =
        json['confusionGroups'] as Map<String, dynamic>? ?? const {};
    final parsedGroups = <String, List<List<String>>>{};
    for (final entry in rawGroups.entries) {
      final groups = (entry.value as List<dynamic>)
          .map(
            (g) => (g as List<dynamic>)
                .map((w) => (w as String).toLowerCase())
                .toList(),
          )
          .toList();
      parsedGroups[entry.key] = groups;
    }

    return LanguagePack(
      code: json['code'] as String,
      nativeName: json['nativeName'] as String,
      englishName: json['englishName'] as String,
      textDirection: json['textDirection'] as String? ?? 'ltr',
      quickChars: (json['quickChars'] as List<dynamic>? ?? const [])
          .cast<String>(),
      readabilityMetric: json['readabilityMetric'] as String? ?? 'lix',
      abbreviations: (json['abbreviations'] as List<dynamic>? ?? const [])
          .cast<String>(),
      wordlists: parsedLists,
      confusionGroups: parsedGroups,
      sources: (json['sources'] as List<dynamic>? ?? const [])
          .map((e) => LanguageSourceConfig.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String code;
  final String nativeName;
  final String englishName;
  final String textDirection;
  final List<String> quickChars;
  final String readabilityMetric;
  final List<String> abbreviations;
  final Map<String, Set<String>> wordlists;
  final Map<String, List<List<String>>> confusionGroups;
  final List<LanguageSourceConfig> sources;

  Set<String> wordlistFor(String key) => wordlists[key] ?? const {};

  List<List<String>> confusionGroupsFor(String key) =>
      confusionGroups[key] ?? const [];

  bool supportsExercise(ExerciseType type) {
    final key = type.wordlistKey;
    if (key == null) return true;
    return wordlistFor(key).isNotEmpty;
  }

  /// Filters [types] to those supported by this pack.
  /// Falls back to all pack-supported types so callers never receive an empty
  /// list (for example, if only `articles` is enabled in Advanced Mode).
  List<ExerciseType> filterSupportedExercises(Iterable<ExerciseType> types) {
    final supported = types.where(supportsExercise).toList();
    if (supported.isNotEmpty) return supported;
    return ExerciseType.values.where(supportsExercise).toList();
  }
}
