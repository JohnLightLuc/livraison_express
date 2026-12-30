import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/recharge/recharge_options.dart';
import '../../repositories/recharge_repository.dart';

/// Lit les moyens de recharger le crédit.
@injectable
class ReadRechargeOptionsUseCase implements UseCase<RechargeOptions, NoParams> {
  /// Crée le cas d'usage.
  const ReadRechargeOptionsUseCase(this._repository);

  final RechargeRepository _repository;

  @override
  Future<Result<RechargeOptions>> call(NoParams params) =>
      _repository.readOptions();
}
