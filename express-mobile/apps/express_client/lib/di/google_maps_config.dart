/// Clé Google Maps, injectée à la compilation :
/// `--dart-define-from-file=../../env/secrets.json`.
abstract final class GoogleMapsConfig {
  /// Clé de l'API (vide si absente).
  static const String apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  /// Vrai si une clé est fournie.
  static bool get hasKey => apiKey.isNotEmpty;
}
