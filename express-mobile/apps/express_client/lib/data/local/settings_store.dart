/// Stockage local des réglages.
abstract interface class SettingsStore {
  /// Code de l'apparence enregistrée, ou `null`.
  String? readThemeCode();

  /// Enregistre le code de l'apparence.
  Future<void> writeThemeCode(String code);
}
