import 'package:core/core.dart';

import '../entities/job/wallet.dart';

/// Crédit prépayé du livreur.
abstract interface class WalletRepository {
  /// Portefeuille courant, ré-émis à chaque mouvement.
  Stream<Result<Wallet>> watchWallet();

  /// Vérifie que le crédit permet de recevoir des courses.
  Future<Result<void>> ensureCredit();
}
