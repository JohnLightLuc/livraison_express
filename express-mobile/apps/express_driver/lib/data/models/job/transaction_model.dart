/// Mouvement de crédit tel que renvoyé par l'API.
final class TransactionModel {
  /// Crée un modèle de mouvement.
  const TransactionModel({
    required this.id,
    required this.amount,
    required this.isRecharge,
  });

  /// Identifiant.
  final String id;

  /// Montant signé, en FCFA.
  final int amount;

  /// Vrai pour une recharge.
  final bool isRecharge;
}
