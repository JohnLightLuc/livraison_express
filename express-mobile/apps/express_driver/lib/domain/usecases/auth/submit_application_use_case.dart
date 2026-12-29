import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../entities/auth/driver_application.dart';
import '../../repositories/auth_repository.dart';

/// Envoie le dossier d'inscription du livreur.
@injectable
class SubmitApplicationUseCase implements UseCase<Account, DriverApplication> {
  /// Crée le cas d'usage.
  const SubmitApplicationUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(DriverApplication params) =>
      _repository.submitApplication(
        DriverApplication(
          firstName: params.firstName.trim(),
          lastName: params.lastName.trim(),
          zone: params.zone,
          vehicle: params.vehicle,
          documents: params.documents,
          expiries: params.expiries,
        ),
      );
}
