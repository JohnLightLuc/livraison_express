/// Un mode de livraison chiffré par le serveur.
final class QuoteModeModel {
  /// Crée le modèle.
  const QuoteModeModel({
    required this.key,
    required this.price,
    required this.min,
    required this.max,
  });

  /// Code du mode (`urgent`, `standard`, `economy`).
  final String key;

  /// Prix recommandé, en FCFA.
  final int price;

  /// Prix minimum accepté.
  final int min;

  /// Prix maximum accepté.
  final int max;
}
