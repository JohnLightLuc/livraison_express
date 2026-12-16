import '../../models/job/wallet_model.dart';

/// Appels distants du crédit prépayé.
abstract interface class WalletRemoteDataSource {
  /// Portefeuille courant, ré-émis à chaque mouvement.
  Stream<WalletModel> watchWallet();

  /// Ajoute [amount] FCFA.
  Future<void> recharge(int amount);

  /// Lève `InsufficientCreditException` si le crédit est trop bas.
  Future<void> ensureCredit();
}
