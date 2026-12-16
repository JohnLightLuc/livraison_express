/// Phase de la vérification du code.
enum OtpStatus {
  /// Saisie en cours.
  idle,

  /// Vérification en cours.
  verifying,

  /// Code accepté.
  verified,

  /// Code refusé ou erreur.
  failure,
}
