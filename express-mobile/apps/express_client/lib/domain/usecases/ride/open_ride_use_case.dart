import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/ride/open_ride.dart';
import '../../repositories/ride_repository.dart';

/// Relit une course sur le serveur pour la reprendre.
@injectable
class OpenRideUseCase implements UseCase<OpenRide, String> {
  /// Crée le cas d'usage.
  const OpenRideUseCase(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<OpenRide>> call(String params) => _repository.open(params);
}
