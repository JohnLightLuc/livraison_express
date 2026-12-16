/// Phase de la page « dossier en validation ».
enum PendingStatus {
  /// En attente de la décision d'Express.
  waiting,

  /// Validation simulée en cours (développement).
  simulating,

  /// Échec de la simulation.
  failure,
}
