import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/wallet.dart';
import '../../repositories/wallet_repository.dart';

/// Flux du portefeuille du livreur.
@injectable
class WatchWalletUseCase {
  /// Crée le cas d'usage.
  const WatchWalletUseCase(this._repository);

  final WalletRepository _repository;

  /// Écoute le portefeuille.
  Stream<Result<Wallet>> call() => _repository.watchWallet();
}
