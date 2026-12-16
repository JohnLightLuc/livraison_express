/// Chances qu'une offre soit acceptée par les livreurs.
enum AcceptanceChance {
  /// Prix bas : peu de livreurs accepteront.
  low,

  /// Prix proche du recommandé.
  good,

  /// Prix généreux : réponse rapide attendue.
  high,
}
