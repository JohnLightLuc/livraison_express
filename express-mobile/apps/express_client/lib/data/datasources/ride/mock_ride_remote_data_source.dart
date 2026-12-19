import 'package:injectable/injectable.dart';

import '../../mappers/path_interpolator.dart';
import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/ride/driver_offer_model.dart';
import '../../models/ride/open_ride_model.dart';
import '../../models/ride/tracking_model.dart';
import '../auth/mock_latency.dart';
import 'ride_remote_data_source.dart';
import 'ride_timing.dart';

/// Simulacre du suivi de course (le backend n'est pas opérationnel).
///
/// Trois livreurs répondent l'un après l'autre (dont une contre-offre plus
/// chère) ; puis un livreur rejoint le retrait, récupère le colis et livre en
/// suivant le tracé.
@lazySingleton
class MockRideRemoteDataSource implements RideRemoteDataSource {
  /// Crée le simulacre au rythme normal.
  MockRideRemoteDataSource() : _timing = RideTiming.normal;

  /// Crée le simulacre avec un rythme choisi (tests).
  MockRideRemoteDataSource.withTiming(this._timing);

  final RideTiming _timing;

  static const double _approachOffsetDegrees = 0.012;
  static const int _counterOfferExtra = 150;
  static const int _priceStep = 50;

  @override
  Stream<List<DriverOfferModel>> watchOffers({
    required String orderId,
    required int price,
  }) async* {
    final offers = <DriverOfferModel>[];
    final script = [
      (
        _timing.firstOffer,
        DriverOfferModel(
          id: 'o1',
          driverName: 'Kouassi Y.',
          rating: 4.8,
          vehicleCode: 'moto',
          etaMinutes: 4,
          price: price,
        ),
      ),
      (
        _timing.nextOffer,
        DriverOfferModel(
          id: 'o2',
          driverName: 'Mariam T.',
          rating: 4.9,
          vehicleCode: 'moto',
          etaMinutes: 3,
          price: price + _counterOfferExtra,
        ),
      ),
      (
        _timing.nextOffer,
        DriverOfferModel(
          id: 'o3',
          driverName: 'Ibrahim S.',
          rating: 4.6,
          vehicleCode: 'moto',
          etaMinutes: 7,
          price: _roundToStep(price * 0.95),
        ),
      ),
    ];
    for (final (delay, offer) in script) {
      await Future<void>.delayed(delay);
      offers.add(offer);
      yield List.unmodifiable(offers);
    }
  }

  @override
  Future<void> acceptOffer({
    required String orderId,
    required String offerId,
  }) => Future<void>.delayed(kMockLatency ~/ 2);

  @override
  Stream<TrackingModel> watchTracking({
    required String orderId,
    required List<GeoPointModel> path,
  }) async* {
    final pickup = path.first;
    final start = GeoPointModel(
      pickup.latitude + _approachOffsetDegrees,
      pickup.longitude - _approachOffsetDegrees,
    );
    for (var i = 1; i <= _timing.approachTicks; i++) {
      await Future<void>.delayed(_timing.tick);
      final f = i / _timing.approachTicks;
      yield TrackingModel(
        stageCode: 'to_pickup',
        position: PathInterpolator.lerp(start, pickup, f),
        etaMinutes: ((1 - f) * 4).ceil(),
      );
    }
    for (var i = 0; i < _timing.pickupTicks; i++) {
      await Future<void>.delayed(_timing.tick);
      yield TrackingModel(
        stageCode: 'picked_up',
        position: pickup,
        etaMinutes: 0,
      );
    }
    for (var i = 1; i <= _timing.deliveryTicks; i++) {
      await Future<void>.delayed(_timing.tick);
      final f = i / _timing.deliveryTicks;
      yield TrackingModel(
        stageCode: 'delivering',
        position: PathInterpolator.pointAt(path, f),
        etaMinutes: ((1 - f) * 12).ceil(),
      );
    }
    yield TrackingModel(
      stageCode: 'delivered',
      position: path.last,
      etaMinutes: 0,
    );
  }

  @override
  Future<OpenRideModel> open(String orderId) async {
    await Future<void>.delayed(kMockLatency ~/ 2);
    return OpenRideModel(
      orderId: orderId,
      statusCode: 'requested',
      pickup: const PlaceModel(
        id: 'mock-pickup',
        name: 'Plateau Cathédrale',
        area: 'Plateau',
        latitude: 5.3245,
        longitude: -4.0190,
      ),
      dropoff: const PlaceModel(
        id: 'mock-dropoff',
        name: 'Angré 8e tranche',
        area: 'Cocody',
        latitude: 5.4067,
        longitude: -3.9936,
      ),
      path: const [],
      price: 1500,
    );
  }

  @override
  Future<void> cancel(String orderId) =>
      Future<void>.delayed(kMockLatency ~/ 2);

  @override
  Future<void> rateDriver({required String orderId, required int score}) =>
      Future<void>.delayed(kMockLatency ~/ 2);

  int _roundToStep(double value) => (value / _priceStep).round() * _priceStep;
}
