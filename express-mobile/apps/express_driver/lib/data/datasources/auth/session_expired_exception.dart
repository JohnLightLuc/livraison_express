/// Le serveur a refusé le jeton d'accès : la session n'est plus valide.
class SessionExpiredException implements Exception {
  /// Crée l'exception.
  const SessionExpiredException();
}
