/// Le serveur refuse la livraison : le livreur est trop loin de la destination.
final class TooFarException implements Exception {
  /// Crée l'exception.
  const TooFarException({
    required this.distanceMeters,
    required this.maximumMeters,
  });

  /// Distance du livreur à la destination, en mètres.
  final int distanceMeters;

  /// Distance maximale acceptée, en mètres.
  final int maximumMeters;
}
