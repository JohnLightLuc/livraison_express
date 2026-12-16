import 'package:equatable/equatable.dart';

/// Mouvement du crédit : recharge (positif) ou frais de course (négatif).
final class WalletTransaction extends Equatable {
  /// Crée un mouvement.
  const WalletTransaction({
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

  @override
  List<Object?> get props => [id, amount, isRecharge];
}
