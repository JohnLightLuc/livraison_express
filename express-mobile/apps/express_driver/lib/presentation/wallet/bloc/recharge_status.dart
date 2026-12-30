/// Phase d'une recharge payée dans l'application.
enum RechargeStatus {
  /// Lecture des moyens de recharge.
  loading,

  /// Saisie du montant et de l'opérateur.
  editing,

  /// Création du paiement.
  starting,

  /// Page de l'opérateur ouverte, résultat attendu.
  waiting,

  /// Crédit ajouté.
  succeeded,

  /// Paiement refusé, abandonné ou expiré.
  declined,

  /// Pas de réponse de l'opérateur à la fin du suivi : le crédit arrivera
  /// s'il confirme plus tard.
  unconfirmed,

  /// Erreur technique.
  failure,
}
