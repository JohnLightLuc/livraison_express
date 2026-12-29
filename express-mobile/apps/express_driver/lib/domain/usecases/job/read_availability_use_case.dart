import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/driver_availability.dart';
import '../../repositories/dispatch_repository.dart';

/// Lit la disponibilité enregistrée par le serveur (en ligne, sac isotherme).
@injectable
class ReadAvailabilityUseCase implements UseCase<DriverAvailability, NoParams> {
  /// Crée le cas d'usage.
  const ReadAvailabilityUseCase(this._repository);

  final DispatchRepository _repository;

  @override
  Future<Result<DriverAvailability>> call(NoParams params) =>
      _repository.availability();
}
