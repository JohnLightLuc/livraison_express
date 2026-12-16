import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/ride/tracking_snapshot.dart';
import '../../repositories/ride_repository.dart';
import 'watch_tracking_params.dart';

/// Flux de position du livreur et d'avancement de la course.
@injectable
class WatchTrackingUseCase {
  /// Crée le cas d'usage.
  const WatchTrackingUseCase(this._repository);

  final RideRepository _repository;

  /// Écoute le suivi.
  Stream<Result<TrackingSnapshot>> call(WatchTrackingParams params) =>
      _repository.watchTracking(orderId: params.orderId, path: params.path);
}
