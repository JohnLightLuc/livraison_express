import 'dart:math' as math;

import '../../models/order/place_model.dart';

/// Estimation locale d'un trajet : distance, durée et prix standard.
///
/// Prix standard = 500 F + 100 F par km, arrondi aux 50 F. Distance routière =
/// distance à vol d'oiseau × 1,3 ; vitesse moyenne : 23 km/h.
abstract final class StandardPrice {
  static const double _roadFactor = 1.3;
  static const double _kmPerMinute = 23 / 60;
  static const int _basePrice = 500;
  static const int _pricePerKm = 100;
  static const int _step = 50;
  static const double _earthRadiusKm = 6371;

  /// Distance à vol d'oiseau entre deux positions, en mètres.
  static int straightMeters(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) => (_haversineKm(fromLat, fromLng, toLat, toLng) * 1000).round();

  /// Distance routière estimée entre deux lieux, en km.
  static double roadKm(PlaceModel a, PlaceModel b) =>
      _haversineKm(a.latitude, a.longitude, b.latitude, b.longitude) *
      _roadFactor;

  static double _haversineKm(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) {
    double rad(double deg) => deg * math.pi / 180;
    final dLat = rad(toLat - fromLat);
    final dLng = rad(toLng - fromLng);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(fromLat)) *
            math.cos(rad(toLat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * _earthRadiusKm * math.asin(math.sqrt(h));
  }

  /// Prix standard d'une distance de [km], en FCFA.
  static int priceFor(double km) =>
      ((_basePrice + _pricePerKm * km) / _step).round() * _step;

  /// Durée d'un trajet de [km], en minutes.
  static int minutesFor(double km) => (km / _kmPerMinute).round();
}
