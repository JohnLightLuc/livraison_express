import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/auth_repository.dart';

/// Ferme la session.
@injectable
class SignOutUseCase implements UseCase<void, NoParams> {
  /// Crée le cas d'usage.
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.signOut();
}
