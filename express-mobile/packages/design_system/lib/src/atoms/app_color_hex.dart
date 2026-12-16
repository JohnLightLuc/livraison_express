import 'package:flutter/painting.dart';

/// Conversion d'une couleur en notation hexadécimale `#rrggbb` (pour le SVG).
extension AppColorHex on Color {
  /// Notation `#rrggbb` (sans transparence).
  String get hex =>
      '#${(toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}
