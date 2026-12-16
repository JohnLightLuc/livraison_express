import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';
import 'complete_profile_params.dart';

/// Enregistre le prénom et le nom du client à sa première connexion.
@injectable
class CompleteProfileUseCase
    implements UseCase<Account, CompleteProfileParams> {
  /// Crée le cas d'usage.
  const CompleteProfileUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(CompleteProfileParams params) =>
      _repository.completeProfile(
        firstName: params.firstName.trim(),
        lastName: params.lastName.trim(),
      );
}
