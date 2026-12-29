import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/ride_repository.dart';
import 'rate_driver_params.dart';

/// Note le livreur après la livraison.
@injectable
class RateDriverUseCase implements UseCase<void, RateDriverParams> {
  /// Crée le cas d'usage.
  const RateDriverUseCase(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<void>> call(RateDriverParams params) =>
      _repository.rateDriver(orderId: params.orderId, score: params.score);
}
