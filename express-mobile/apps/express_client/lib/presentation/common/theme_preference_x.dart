import 'package:flutter/material.dart';

import '../../domain/entities/settings/theme_preference.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé et mode Flutter d'une [ThemePreference].
extension ThemePreferenceX on ThemePreference {
  /// Mode de thème Flutter correspondant.
  ThemeMode get mode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  /// Nom affiché.
  String label(AppLocalizations l10n) => switch (this) {
    ThemePreference.system => l10n.themeSystem,
    ThemePreference.light => l10n.themeLight,
    ThemePreference.dark => l10n.themeDark,
  };
}
