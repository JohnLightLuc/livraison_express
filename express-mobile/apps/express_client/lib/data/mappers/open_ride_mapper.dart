import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/ride/open_ride.dart';
import '../../domain/entities/ride/open_ride_stage.dart';
import '../models/ride/open_ride_model.dart';
import 'driver_offer_mapper.dart';
import 'place_mapper.dart';

/// Convertit [OpenRideModel] en [OpenRide].
abstract final class OpenRideMapper {
  /// Entité métier ; un statut inconnu est traité comme une course fermée.
  static OpenRide toEntity(OpenRideModel model) {
    final driver = model.driver;
    return OpenRide(
      orderId: model.orderId,
      stage: OpenRideStage.fromCode(model.statusCode) ?? OpenRideStage.closed,
      pickup: PlaceMapper.toEntity(model.pickup),
      dropoff: PlaceMapper.toEntity(model.dropoff),
      path: [for (final p in model.path) GeoPoint(p.latitude, p.longitude)],
      price: model.price,
      driver: driver == null ? null : DriverOfferMapper.toEntity(driver),
    );
  }
}
