/// Phase du renvoi des documents refusés.
enum ReplaceDocumentStatus {
  /// Choix des nouvelles photos.
  editing,

  /// Envoi d'un document en cours.
  sending,

  /// Le document est parti en vérification.
  sent,

  /// Échec de la photo ou de l'envoi.
  failure,
}
