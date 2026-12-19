/// Phase de l'écran d'historique.
enum HistoryPhase {
  /// Premier chargement.
  loading,

  /// Liste affichée.
  ready,

  /// Échec du premier chargement.
  failure,
}
