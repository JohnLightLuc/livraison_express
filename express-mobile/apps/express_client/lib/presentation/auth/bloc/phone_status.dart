/// Phase de la saisie du numéro.
enum PhoneStatus {
  /// Saisie en cours.
  initial,

  /// Envoi du code en cours.
  sending,

  /// Code envoyé.
  sent,

  /// Échec de l'envoi.
  failure,
}
