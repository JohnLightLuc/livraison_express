/// Le serveur a fermé la course pendant qu'elle était en cours (annulée par le client).
final class RideClosedException implements Exception {
  /// Crée l'exception ; [status] est le statut renvoyé par le serveur.
  const RideClosedException(this.status);

  /// Statut de la course côté serveur.
  final String status;
}
