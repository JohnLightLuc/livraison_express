import 'package:core/core.dart';

import '../entities/settings/theme_preference.dart';

/// Réglages de l'application stockés sur l'appareil.
abstract interface class SettingsRepository {
  /// Apparence enregistrée ([ThemePreference.system] par défaut).
  Future<Result<ThemePreference>> readTheme();

  /// Enregistre l'apparence choisie.
  Future<Result<void>> saveTheme(ThemePreference preference);
}
