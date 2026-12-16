/// Erreurs de saisie d'une commande, détectées localement.
enum OrderFormError {
  /// Départ ou destination manquant.
  routeIncomplete,

  /// Départ et destination identiques.
  sameAddress,

  /// Numéro du destinataire invalide.
  recipientInvalid,
}
