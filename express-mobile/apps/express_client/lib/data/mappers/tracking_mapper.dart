import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/ride/ride_stage.dart';
import '../../domain/entities/ride/tracking_snapshot.dart';
import '../models/ride/tracking_model.dart';

/// Convertit [TrackingModel] en [TrackingSnapshot].
abstract final class TrackingMapper {
  /// Entité métier ; une étape inconnue retombe sur [RideStage.toPickup].
  static TrackingSnapshot toEntity(TrackingModel model) => TrackingSnapshot(
    stage: RideStage.fromCode(model.stageCode) ?? RideStage.toPickup,
    driverPosition: GeoPoint(model.position.latitude, model.position.longitude),
    etaMinutes: model.etaMinutes,
  );
}
