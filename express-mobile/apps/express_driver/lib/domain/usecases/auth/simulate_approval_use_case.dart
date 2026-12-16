import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';

/// Développement uniquement : simule la validation du dossier.
@injectable
class SimulateApprovalUseCase implements UseCase<Account, NoParams> {
  /// Crée le cas d'usage.
  const SimulateApprovalUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(NoParams params) =>
      _repository.simulateApproval();
}
