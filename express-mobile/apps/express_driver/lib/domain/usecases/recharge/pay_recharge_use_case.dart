import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/recharge_repository.dart';
import 'pay_recharge_params.dart';

/// Lance le paiement d'une recharge et ouvre la page de l'opérateur.
@injectable
class PayRechargeUseCase implements UseCase<String, PayRechargeParams> {
  /// Crée le cas d'usage.
  const PayRechargeUseCase(this._repository);

  final RechargeRepository _repository;

  @override
  Future<Result<String>> call(PayRechargeParams params) =>
      _repository.pay(amount: params.amount, methodId: params.methodId);
}
