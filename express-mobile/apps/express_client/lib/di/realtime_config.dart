/// Serveur temps réel (Reverb), injecté à la compilation :
/// `--dart-define-from-file=../../env/secrets.json`
/// (clés `REVERB_HOST`, `REVERB_PORT`, `REVERB_KEY`, `REVERB_SCHEME`).
abstract final class RealtimeConfig {
  /// Hôte du serveur (vide : pas de temps réel, simple relecture).
  static const String host = String.fromEnvironment('REVERB_HOST');

  /// Port du serveur.
  static const int port = int.fromEnvironment(
    'REVERB_PORT',
    defaultValue: 8080,
  );

  /// Clé publique de l'application Reverb.
  static const String key = String.fromEnvironment('REVERB_KEY');

  /// `https` pour une connexion chiffrée (wss).
  static const String scheme = String.fromEnvironment(
    'REVERB_SCHEME',
    defaultValue: 'http',
  );

  /// Vrai si le temps réel est configuré.
  static bool get isEnabled => host.isNotEmpty && key.isNotEmpty;
}
