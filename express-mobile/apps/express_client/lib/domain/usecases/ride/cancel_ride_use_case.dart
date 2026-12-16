import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/ride_repository.dart';

/// Annule une course avant le retrait du colis.
@injectable
class CancelRideUseCase implements UseCase<void, String> {
  /// Crée le cas d'usage.
  const CancelRideUseCase(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<void>> call(String params) => _repository.cancel(params);
}
