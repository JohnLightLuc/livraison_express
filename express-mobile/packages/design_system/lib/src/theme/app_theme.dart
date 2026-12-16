import 'package:flutter/material.dart';

import '../tokens/app_font_families.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_tokens.dart';
import 'app_page_transitions_builder.dart';

/// Point d'entrée unique des thèmes Express.
abstract final class AppTheme {
  /// Thème pour [brightness].
  static ThemeData of(Brightness brightness) {
    final tokens = brightness == Brightness.dark
        ? AppTokens.dark
        : AppTokens.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.brand,
      onPrimary: tokens.onBrand,
      secondary: tokens.accent,
      onSecondary: tokens.onAccent,
      error: tokens.danger,
      onError: tokens.surface100,
      surface: tokens.surface100,
      onSurface: tokens.ink,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFontFamilies.body,
      scaffoldBackgroundColor: tokens.surface100,
      canvasColor: tokens.surface100,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: tokens.line,
      textSelectionTheme: TextSelectionThemeData(cursorColor: tokens.focus),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
        },
      ),
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.lg),
      ),
      extensions: [tokens],
    );
  }

  /// Thème clair.
  static ThemeData get light => of(Brightness.light);

  /// Thème sombre.
  static ThemeData get dark => of(Brightness.dark);
}
