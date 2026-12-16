import 'transaction_model.dart';

/// Portefeuille tel que renvoyé par l'API.
final class WalletModel {
  /// Crée un modèle de portefeuille.
  const WalletModel({
    required this.balance,
    required this.todayEarnings,
    required this.todayDeliveries,
    required this.transactions,
  });

  /// Crédit disponible.
  final int balance;

  /// Gains nets du jour.
  final int todayEarnings;

  /// Courses livrées aujourd'hui.
  final int todayDeliveries;

  /// Derniers mouvements.
  final List<TransactionModel> transactions;
}
