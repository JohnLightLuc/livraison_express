import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';

/// Restaure la session au démarrage.
@injectable
class RestoreSessionUseCase implements UseCase<Account?, NoParams> {
  /// Crée le cas d'usage.
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account?>> call(NoParams params) =>
      _repository.restoreSession();
}
