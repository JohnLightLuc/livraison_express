/// Phase de l'inscription.
enum SignupStatus {
  /// Saisie en cours.
  initial,

  /// Envoi du dossier en cours.
  saving,

  /// Dossier envoyé.
  saved,

  /// Échec de l'envoi.
  failure,
}
