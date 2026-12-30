import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';

/// Relit le compte sur le serveur : un dossier validé ouvre l'application.
@injectable
class RefreshAccountUseCase implements UseCase<Account, NoParams> {
  /// Crée le cas d'usage.
  const RefreshAccountUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(NoParams params) => _repository.refreshAccount();
}
