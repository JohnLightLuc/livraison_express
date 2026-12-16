/// Offre de livreur telle que renvoyée par l'API.
final class DriverOfferModel {
  /// Crée un modèle d'offre.
  const DriverOfferModel({
    required this.id,
    required this.driverName,
    required this.rating,
    required this.vehicleCode,
    required this.etaMinutes,
    required this.price,
  });

  /// Identifiant.
  final String id;

  /// Nom affiché du livreur.
  final String driverName;

  /// Note sur 5.
  final double rating;

  /// Code du véhicule.
  final String vehicleCode;

  /// Minutes avant l'arrivée.
  final int etaMinutes;

  /// Prix demandé, en FCFA.
  final int price;
}
