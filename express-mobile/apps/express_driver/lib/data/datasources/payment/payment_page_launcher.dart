/// Ouverture de la page de paiement hors de l'application.
abstract interface class PaymentPageLauncher {
  /// Ouvre [url] ; renvoie `false` si aucune application ne peut le traiter.
  Future<bool> open(String url);
}
