import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  const AppTheme._();

  static const _ember = Color(0xFFE86F2D);
  static const _pine = Color(0xFF1C6B58);
  static const _night = Color(0xFF111318);
  static const _mist = Color(0xFFF6F2EC);
  static const _stone = Color(0xFF8D8072);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _pine,
      brightness: Brightness.light,
      primary: _pine,
      secondary: _ember,
      surface: _mist,
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFFFAF8F3),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.94),
        indicatorColor: _pine.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _ember,
      brightness: Brightness.dark,
      primary: const Color(0xFF6DD6B4),
      secondary: _ember,
      surface: const Color(0xFF191C22),
    );

    return _base(colorScheme).copyWith(
      scaffoldBackgroundColor: _night,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF181B20).withValues(alpha: 0.95),
        indicatorColor: _ember.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  static ThemeData _base(ColorScheme colorScheme) {
    final textTheme = GoogleFonts.interTextTheme().apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme.copyWith(
        displaySmall: GoogleFonts.playfairDisplay(
          fontSize: 38,
          fontWeight: FontWeight.w800,
          height: 1.04,
          letterSpacing: 0,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.34),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      extensions: const [
        RoadLorePalette(
          ember: _ember,
          pine: _pine,
          night: _night,
          mist: _mist,
          stone: _stone,
        ),
      ],
    );
  }
}

class RoadLorePalette extends ThemeExtension<RoadLorePalette> {
  const RoadLorePalette({
    required this.ember,
    required this.pine,
    required this.night,
    required this.mist,
    required this.stone,
  });

  final Color ember;
  final Color pine;
  final Color night;
  final Color mist;
  final Color stone;

  @override
  RoadLorePalette copyWith({
    Color? ember,
    Color? pine,
    Color? night,
    Color? mist,
    Color? stone,
  }) {
    return RoadLorePalette(
      ember: ember ?? this.ember,
      pine: pine ?? this.pine,
      night: night ?? this.night,
      mist: mist ?? this.mist,
      stone: stone ?? this.stone,
    );
  }

  @override
  RoadLorePalette lerp(ThemeExtension<RoadLorePalette>? other, double t) {
    if (other is! RoadLorePalette) return this;
    return RoadLorePalette(
      ember: Color.lerp(ember, other.ember, t)!,
      pine: Color.lerp(pine, other.pine, t)!,
      night: Color.lerp(night, other.night, t)!,
      mist: Color.lerp(mist, other.mist, t)!,
      stone: Color.lerp(stone, other.stone, t)!,
    );
  }
}
