import '../../domain/entities/job/geo_point.dart';
import '../../domain/entities/job/job_request.dart';
import '../models/job/job_request_model.dart';

/// Convertit [JobRequestModel] en [JobRequest].
abstract final class JobRequestMapper {
  /// Entité métier.
  static JobRequest toEntity(JobRequestModel model) => JobRequest(
    id: model.id,
    pickupName: model.pickupName,
    dropoffName: model.dropoffName,
    pickup: GeoPoint(model.pickup.latitude, model.pickup.longitude),
    dropoff: GeoPoint(model.dropoff.latitude, model.dropoff.longitude),
    distanceKm: model.distanceKm,
    durationMinutes: model.durationMinutes,
    clientPrice: model.clientPrice,
    needsInsulatedBag: model.needsInsulatedBag,
    expiresInSeconds: model.expiresInSeconds,
    serverMinPrice: model.minPrice,
    serverMaxPrice: model.maxPrice,
    step: model.priceStep ?? JobRequest.priceStep,
    path: [for (final p in model.path) GeoPoint(p.latitude, p.longitude)],
  );
}
