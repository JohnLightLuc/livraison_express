import '../order/geo_point_model.dart';
import '../order/place_model.dart';
import 'driver_offer_model.dart';

/// Course relue telle que renvoyée par l'API.
final class OpenRideModel {
  /// Crée le modèle.
  const OpenRideModel({
    required this.orderId,
    required this.statusCode,
    required this.pickup,
    required this.dropoff,
    required this.path,
    required this.price,
    this.driver,
  });

  /// Identifiant.
  final String orderId;

  /// Code du statut.
  final String statusCode;

  /// Retrait.
  final PlaceModel pickup;

  /// Livraison.
  final PlaceModel dropoff;

  /// Tracé.
  final List<GeoPointModel> path;

  /// Prix.
  final int price;

  /// Livreur choisi.
  final DriverOfferModel? driver;
}
