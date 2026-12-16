/// Phase d'une course côté client.
enum RideStatus {
  /// En attente d'offres de livreurs.
  searching,

  /// Acceptation d'une offre en cours.
  accepting,

  /// Course acceptée, suivi du livreur.
  tracking,

  /// Colis livré.
  delivered,

  /// Course annulée.
  cancelled,

  /// Échec d'un appel.
  failure,
}
