import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_store.dart';

/// Réglages stockés dans les préférences de l'appareil.
@LazySingleton(as: SettingsStore)
class SharedPreferencesSettingsStore implements SettingsStore {
  /// Crée le stockage.
  const SharedPreferencesSettingsStore(this._preferences);

  final SharedPreferences _preferences;

  static const String _themeKey = 'theme_preference';
  static const String _onboardingKey = 'onboarding_seen';

  @override
  String? readThemeCode() => _preferences.getString(_themeKey);

  @override
  Future<void> writeThemeCode(String code) =>
      _preferences.setString(_themeKey, code);

  @override
  bool readOnboardingSeen() => _preferences.getBool(_onboardingKey) ?? false;

  @override
  Future<void> writeOnboardingSeen({required bool seen}) =>
      _preferences.setBool(_onboardingKey, seen);
}
