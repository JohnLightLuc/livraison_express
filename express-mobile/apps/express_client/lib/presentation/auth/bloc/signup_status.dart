/// Phase de l'inscription.
enum SignupStatus {
  /// Saisie en cours.
  initial,

  /// Enregistrement en cours.
  saving,

  /// Profil enregistré.
  saved,

  /// Échec de l'enregistrement.
  failure,
}
