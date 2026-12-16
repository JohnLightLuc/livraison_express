import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/wallet_repository.dart';

/// Recharge le crédit du livreur (montant en FCFA).
@injectable
class RechargeWalletUseCase implements UseCase<void, int> {
  /// Crée le cas d'usage.
  const RechargeWalletUseCase(this._repository);

  final WalletRepository _repository;

  @override
  Future<Result<void>> call(int params) => _repository.recharge(params);
}
