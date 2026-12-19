/// Le serveur refuse la commande : le client a déjà trop de courses en cours.
final class ActiveOrderLimitException implements Exception {
  /// Crée l'exception.
  const ActiveOrderLimitException();
}
