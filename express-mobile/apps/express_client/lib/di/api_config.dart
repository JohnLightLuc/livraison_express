/// Adresse du serveur Express, injectée à la compilation :
/// `--dart-define-from-file=../../env/secrets.json` (clé `API_BASE_URL`).
abstract final class ApiConfig {
  /// URL de base de l'API v1, terminée par `/` (vide si absente : simulacres).
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  /// Vrai si un serveur est configuré.
  static bool get hasServer => baseUrl.isNotEmpty;
}
