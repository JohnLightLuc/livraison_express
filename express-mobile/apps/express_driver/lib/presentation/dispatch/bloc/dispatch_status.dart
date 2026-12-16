/// Phase de l'activité du livreur.
enum DispatchStatus {
  /// Hors ligne : aucune demande reçue.
  offline,

  /// En ligne, en attente d'une demande.
  waiting,

  /// Une demande est proposée.
  offered,

  /// Acceptation en cours.
  accepting,

  /// Course acceptée, en cours.
  ongoing,

  /// Course livrée : décompte affiché.
  delivered,

  /// Échec d'un appel.
  failure,
}
