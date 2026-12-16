/// Phase de l'écran des gains.
enum WalletStatus {
  /// Chargement du portefeuille.
  loading,

  /// Portefeuille affiché.
  ready,

  /// Recharge en cours.
  recharging,

  /// Recharge réussie.
  recharged,

  /// Échec d'un appel.
  failure,
}
