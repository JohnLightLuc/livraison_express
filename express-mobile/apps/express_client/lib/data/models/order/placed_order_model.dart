/// Commande enregistrée telle que renvoyée par l'API.
final class PlacedOrderModel {
  /// Crée un modèle de commande.
  const PlacedOrderModel({
    required this.id,
    required this.price,
    required this.modeCode,
  });

  /// Identifiant.
  final String id;

  /// Prix proposé, en FCFA.
  final int price;

  /// Code du mode de livraison.
  final String modeCode;
}
