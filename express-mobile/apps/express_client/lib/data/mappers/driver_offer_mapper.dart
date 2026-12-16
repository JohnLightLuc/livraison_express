import '../../domain/entities/ride/driver_offer.dart';
import '../../domain/entities/ride/ride_vehicle.dart';
import '../models/ride/driver_offer_model.dart';

/// Convertit [DriverOfferModel] en [DriverOffer].
abstract final class DriverOfferMapper {
  /// Entité métier ; un véhicule inconnu retombe sur [RideVehicle.moto].
  static DriverOffer toEntity(DriverOfferModel model) => DriverOffer(
    id: model.id,
    driverName: model.driverName,
    rating: model.rating,
    vehicle: RideVehicle.fromCode(model.vehicleCode) ?? RideVehicle.moto,
    etaMinutes: model.etaMinutes,
    price: model.price,
  );
}
