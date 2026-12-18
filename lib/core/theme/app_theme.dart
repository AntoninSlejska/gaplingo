import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

enum ReadingThemeMode {
  system,
  light,
  sepia,
  dark;

  static ReadingThemeMode fromStorage(String? value) {
    return ReadingThemeMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ReadingThemeMode.system,
    );
  }
}

@immutable
class ReadingThemeExtension extends ThemeExtension<ReadingThemeExtension> {
  const ReadingThemeExtension({
    required this.paperBg,
    required this.paperText,
    required this.paperMuted,
    required this.correctBg,
    required this.correctFg,
    required this.wrongBg,
    required this.wrongFg,
    required this.hintBg,
    required this.hintFg,
    required this.activeBlankBg,
    required this.activeBlankBorder,
    required this.highlightArticleBg,
    required this.highlightPrepositionBg,
    required this.highlightConjunctionBg,
    required this.highlightAuxiliaryBg,
  });

  final Color paperBg;
  final Color paperText;
  final Color paperMuted;
  final Color correctBg;
  final Color correctFg;
  final Color wrongBg;
  final Color wrongFg;
  final Color hintBg;
  final Color hintFg;
  final Color activeBlankBg;
  final Color activeBlankBorder;
  final Color highlightArticleBg;
  final Color highlightPrepositionBg;
  final Color highlightConjunctionBg;
  final Color highlightAuxiliaryBg;

  static const light = ReadingThemeExtension(
    paperBg: Color(0xFFFCFBF8),
    paperText: Color(0xFF1E2328),
    paperMuted: Color(0xFF5D6670),
    correctBg: Color(0xFFD9F3E4),
    correctFg: Color(0xFF0E623A),
    wrongBg: Color(0xFFFCE2E0),
    wrongFg: Color(0xFF9E1F1A),
    hintBg: Color(0xFFFFF1D6),
    hintFg: Color(0xFF8A5300),
    activeBlankBg: Color(0xFFDCEEF8),
    activeBlankBorder: Color(0xFF0F6B8C),
    highlightArticleBg: Color(0xFFDCEEF8),
    highlightPrepositionBg: Color(0xFFFFEAC7),
    highlightConjunctionBg: Color(0xFFE5DEF8),
    highlightAuxiliaryBg: Color(0xFFD9F0E3),
  );

  static const sepia = ReadingThemeExtension(
    paperBg: Color(0xFFF6EFE0),
    paperText: Color(0xFF3A2E21),
    paperMuted: Color(0xFF71614E),
    correctBg: Color(0xFFD7ECD9),
    correctFg: Color(0xFF1B5E2D),
    wrongBg: Color(0xFFF4D9D2),
    wrongFg: Color(0xFF932419),
    hintBg: Color(0xFFF7E5B7),
    hintFg: Color(0xFF794A00),
    activeBlankBg: Color(0xFFE3E7D3),
    activeBlankBorder: Color(0xFF3E6B5C),
    highlightArticleBg: Color(0xFFD6E6DF),
    highlightPrepositionBg: Color(0xFFF3DDB3),
    highlightConjunctionBg: Color(0xFFE7DFEA),
    highlightAuxiliaryBg: Color(0xFFD8E8D9),
  );

  static const dark = ReadingThemeExtension(
    paperBg: Color(0xFF171B20),
    paperText: Color(0xFFE7EAEE),
    paperMuted: Color(0xFF9AA4B0),
    correctBg: Color(0xFF163D2B),
    correctFg: Color(0xFF7FE0AC),
    wrongBg: Color(0xFF4B1E20),
    wrongFg: Color(0xFFFF9B94),
    hintBg: Color(0xFF473618),
    hintFg: Color(0xFFFFCF7A),
    activeBlankBg: Color(0xFF193847),
    activeBlankBorder: Color(0xFF5FC2E8),
    highlightArticleBg: Color(0xFF1A3A4A),
    highlightPrepositionBg: Color(0xFF463519),
    highlightConjunctionBg: Color(0xFF33284A),
    highlightAuxiliaryBg: Color(0xFF1B3B2E),
  );

  @override
  ReadingThemeExtension copyWith({
    Color? paperBg,
    Color? paperText,
    Color? paperMuted,
    Color? correctBg,
    Color? correctFg,
    Color? wrongBg,
    Color? wrongFg,
    Color? hintBg,
    Color? hintFg,
    Color? activeBlankBg,
    Color? activeBlankBorder,
    Color? highlightArticleBg,
    Color? highlightPrepositionBg,
    Color? highlightConjunctionBg,
    Color? highlightAuxiliaryBg,
  }) {
    return ReadingThemeExtension(
      paperBg: paperBg ?? this.paperBg,
      paperText: paperText ?? this.paperText,
      paperMuted: paperMuted ?? this.paperMuted,
      correctBg: correctBg ?? this.correctBg,
      correctFg: correctFg ?? this.correctFg,
      wrongBg: wrongBg ?? this.wrongBg,
      wrongFg: wrongFg ?? this.wrongFg,
      hintBg: hintBg ?? this.hintBg,
      hintFg: hintFg ?? this.hintFg,
      activeBlankBg: activeBlankBg ?? this.activeBlankBg,
      activeBlankBorder: activeBlankBorder ?? this.activeBlankBorder,
      highlightArticleBg: highlightArticleBg ?? this.highlightArticleBg,
      highlightPrepositionBg:
          highlightPrepositionBg ?? this.highlightPrepositionBg,
      highlightConjunctionBg:
          highlightConjunctionBg ?? this.highlightConjunctionBg,
      highlightAuxiliaryBg: highlightAuxiliaryBg ?? this.highlightAuxiliaryBg,
    );
  }

  @override
  ReadingThemeExtension lerp(
    covariant ThemeExtension<ReadingThemeExtension>? other,
    double t,
  ) {
    if (other is! ReadingThemeExtension) return this;
    return ReadingThemeExtension(
      paperBg: Color.lerp(paperBg, other.paperBg, t)!,
      paperText: Color.lerp(paperText, other.paperText, t)!,
      paperMuted: Color.lerp(paperMuted, other.paperMuted, t)!,
      correctBg: Color.lerp(correctBg, other.correctBg, t)!,
      correctFg: Color.lerp(correctFg, other.correctFg, t)!,
      wrongBg: Color.lerp(wrongBg, other.wrongBg, t)!,
      wrongFg: Color.lerp(wrongFg, other.wrongFg, t)!,
      hintBg: Color.lerp(hintBg, other.hintBg, t)!,
      hintFg: Color.lerp(hintFg, other.hintFg, t)!,
      activeBlankBg: Color.lerp(activeBlankBg, other.activeBlankBg, t)!,
      activeBlankBorder:
          Color.lerp(activeBlankBorder, other.activeBlankBorder, t)!,
      highlightArticleBg:
          Color.lerp(highlightArticleBg, other.highlightArticleBg, t)!,
      highlightPrepositionBg:
          Color.lerp(highlightPrepositionBg, other.highlightPrepositionBg, t)!,
      highlightConjunctionBg:
          Color.lerp(highlightConjunctionBg, other.highlightConjunctionBg, t)!,
      highlightAuxiliaryBg:
          Color.lerp(highlightAuxiliaryBg, other.highlightAuxiliaryBg, t)!,
    );
  }
}

class AppTheme {
  static const _seedColor = Color(0xFF0F6B8C);

  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    },
  );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
      surface: const Color(0xFFF8F9FA),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      pageTransitionsTheme: _pageTransitions,
      extensions: const [ReadingThemeExtension.light],
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  static ThemeData sepia() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3E6B5C),
      brightness: Brightness.light,
      surface: const Color(0xFFF6EFE0),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF2E9D5),
      pageTransitionsTheme: _pageTransitions,
      extensions: const [ReadingThemeExtension.sepia],
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFFFAF5EA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: const Color(0xFFD9CDB8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFEDE2CE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF47B5D8),
      brightness: Brightness.dark,
      surface: const Color(0xFF171B20),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF111418),
      pageTransitionsTheme: _pageTransitions,
      extensions: const [ReadingThemeExtension.dark],
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF1E242B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.35)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF252C35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

extension ReadingThemeContext on BuildContext {
  ReadingThemeExtension get readingTheme =>
      Theme.of(this).extension<ReadingThemeExtension>() ??
      ReadingThemeExtension.light;
}
