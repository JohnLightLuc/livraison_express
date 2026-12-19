/// Le serveur a fermé la course : annulée, expirée faute d'offre choisie, ou en litige.
final class RideClosedException implements Exception {
  /// Crée l'exception ; [status] est le statut renvoyé par le serveur.
  const RideClosedException(this.status);

  /// Statut de la course côté serveur.
  final String status;
}
