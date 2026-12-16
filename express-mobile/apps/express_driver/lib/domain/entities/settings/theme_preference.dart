/// Apparence choisie par l'utilisateur.
enum ThemePreference {
  /// Toujours clair : apparence par défaut, la plus lisible en plein soleil.
  light('light'),

  /// Toujours sombre.
  dark('dark'),

  /// Suit le réglage du téléphone.
  system('system');

  const ThemePreference(this.code);

  /// Code stocké sur l'appareil.
  final String code;

  /// Préférence correspondant à [code], ou `null` si inconnue.
  static ThemePreference? fromCode(String? code) {
    for (final p in values) {
      if (p.code == code) return p;
    }
    return null;
  }
}
