/// Erreurs de saisie du dossier livreur, détectées localement.
enum ApplicationFormError {
  /// Prénom trop court.
  firstNameTooShort,

  /// Nom de famille trop court.
  lastNameTooShort,

  /// Au moins un document manque.
  documentsMissing,
}
