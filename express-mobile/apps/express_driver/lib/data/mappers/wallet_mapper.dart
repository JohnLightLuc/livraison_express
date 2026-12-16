import '../../domain/entities/job/wallet.dart';
import '../../domain/entities/job/wallet_transaction.dart';
import '../models/job/wallet_model.dart';

/// Convertit [WalletModel] en [Wallet].
abstract final class WalletMapper {
  /// Entité métier.
  static Wallet toEntity(WalletModel model) => Wallet(
    balance: model.balance,
    todayEarnings: model.todayEarnings,
    todayDeliveries: model.todayDeliveries,
    transactions: [
      for (final t in model.transactions)
        WalletTransaction(id: t.id, amount: t.amount, isRecharge: t.isRecharge),
    ],
  );
}
