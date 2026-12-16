import 'package:equatable/equatable.dart';

import 'wallet_transaction.dart';

/// Crédit prépayé du livreur et activité du jour.
final class Wallet extends Equatable {
  /// Crée un portefeuille.
  const Wallet({
    required this.balance,
    required this.todayEarnings,
    required this.todayDeliveries,
    required this.transactions,
  });

  /// Crédit disponible, en FCFA.
  final int balance;

  /// Gains nets du jour, en FCFA.
  final int todayEarnings;

  /// Courses livrées aujourd'hui.
  final int todayDeliveries;

  /// Derniers mouvements, du plus récent au plus ancien.
  final List<WalletTransaction> transactions;

  @override
  List<Object?> get props => [
    balance,
    todayEarnings,
    todayDeliveries,
    transactions,
  ];
}
