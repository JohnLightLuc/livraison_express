import 'package:flutter/services.dart';

/// Retours haptiques normalisés.
abstract final class AppHaptics {
  /// Sélection d'un choix.
  static Future<void> select() => HapticFeedback.selectionClick();

  /// Action confirmée.
  static Future<void> confirm() => HapticFeedback.lightImpact();

  /// Erreur de saisie.
  static Future<void> error() => HapticFeedback.mediumImpact();
}
