/// Phase d'une course côté client.
enum RideStatus {
  /// Relecture d'une course rouverte.
  opening,

  /// En attente d'offres de livreurs.
  searching,

  /// Acceptation d'une offre en cours.
  accepting,

  /// Course acceptée, suivi du livreur.
  tracking,

  /// Colis livré : le client note le livreur.
  delivered,

  /// Note envoyée : la course est close.
  finished,

  /// Course annulée.
  cancelled,

  /// Échec d'un appel.
  failure,
}
