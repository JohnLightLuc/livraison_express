import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/wallet_repository.dart';

/// Autorise le passage « en ligne » si le crédit est suffisant.
@injectable
class GoOnlineUseCase implements UseCase<void, NoParams> {
  /// Crée le cas d'usage.
  const GoOnlineUseCase(this._repository);

  final WalletRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.ensureCredit();
}
