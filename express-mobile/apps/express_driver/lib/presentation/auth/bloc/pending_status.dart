/// Phase de la page « dossier en validation ».
enum PendingStatus {
  /// En attente de la décision d'Express.
  waiting,

  /// Relecture du dossier en cours.
  checking,

  /// Échec de la relecture.
  failure,
}
