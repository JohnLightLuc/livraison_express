/// Phase de la commande en cours de saisie.
enum OrderStatus {
  /// Saisie en cours.
  editing,

  /// Estimation du trajet en cours.
  quoting,

  /// Trajet estimé : on peut choisir le mode de livraison.
  quoted,

  /// Mode et destinataire validés : on peut proposer un prix.
  detailsConfirmed,

  /// Envoi de la commande en cours.
  placing,

  /// Commande envoyée, en attente d'offres.
  placed,

  /// Échec d'un appel.
  failure,
}
