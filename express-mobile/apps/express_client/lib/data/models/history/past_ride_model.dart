/// Course de l'historique telle que renvoyée par l'API.
final class PastRideModel {
  /// Crée le modèle.
  const PastRideModel({
    required this.id,
    required this.statusCode,
    required this.pickupName,
    required this.dropoffName,
    required this.price,
    required this.createdAt,
    this.counterpartName,
    this.myRating,
  });

  /// Identifiant.
  final String id;

  /// Code du statut.
  final String statusCode;

  /// Lieu de retrait.
  final String pickupName;

  /// Lieu de livraison.
  final String dropoffName;

  /// Prix, en FCFA.
  final int price;

  /// Date de la commande.
  final DateTime createdAt;

  /// Nom de l'autre partie.
  final String? counterpartName;

  /// Note donnée.
  final int? myRating;
}
