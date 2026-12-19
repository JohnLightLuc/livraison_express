import 'package:core/core.dart';
import 'package:express_client/data/datasources/ride/mock_ride_remote_data_source.dart';
import 'package:express_client/data/datasources/ride/ride_timing.dart';
import 'package:express_client/data/mappers/path_interpolator.dart';
import 'package:express_client/data/mappers/polyline_decoder.dart';
import 'package:express_client/data/models/order/geo_point_model.dart';
import 'package:express_client/data/repositories/ride_repository_impl.dart';
import 'package:express_client/domain/entities/order/geo_point.dart';
import 'package:express_client/domain/entities/ride/driver_offer.dart';
import 'package:express_client/domain/entities/ride/ride_stage.dart';
import 'package:express_client/domain/entities/ride/tracking_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

const fast = RideTiming(
  firstOffer: Duration(milliseconds: 1),
  nextOffer: Duration(milliseconds: 1),
  tick: Duration(milliseconds: 1),
  approachTicks: 2,
  pickupTicks: 1,
  deliveryTicks: 3,
);

void main() {
  test('le simulacre envoie trois offres dont une contre-offre', () async {
    final repo = RideRepositoryImpl(MockRideRemoteDataSource.withTiming(fast));
    final results = await repo.watchOffers(orderId: 'o', price: 1000).toList();
    final last = (results.last as Success<List<DriverOffer>>).value;
    expect(results, hasLength(3));
    expect(last.map((o) => o.price), [1000, 1150, 950]);
  });

  test(
    'le suivi traverse les 4 étapes dans l’ordre et finit sur la destination',
    () async {
      final repo = RideRepositoryImpl(
        MockRideRemoteDataSource.withTiming(fast),
      );
      const path = [GeoPoint(5.30, -4.00), GeoPoint(5.40, -4.00)];
      final snapshots = [
        for (final r
            in await repo.watchTracking(orderId: 'o', path: path).toList())
          (r as Success<TrackingSnapshot>).value,
      ];
      final stages = snapshots.map((s) => s.stage).toSet().toList();
      expect(stages, RideStage.values);
      expect(snapshots.last.driverPosition, path.last);
    },
  );

  test('PathInterpolator donne le milieu d’un tracé droit', () {
    const path = [GeoPointModel(0, 0), GeoPointModel(0, 2)];
    final mid = PathInterpolator.pointAt(path, 0.5);
    expect(mid.longitude, closeTo(1, 1e-9));
  });

  test('PolylineDecoder lit l’exemple de la documentation Google', () {
    final points = PolylineDecoder.decode('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
    expect(points, hasLength(3));
    expect(points.first.latitude, closeTo(38.5, 1e-6));
    expect(points.first.longitude, closeTo(-120.2, 1e-6));
    expect(points.last.latitude, closeTo(43.252, 1e-6));
  });

  test('le simulacre accepte la note du livreur', () async {
    final repo = RideRepositoryImpl(MockRideRemoteDataSource.withTiming(fast));
    expect(
      await repo.rateDriver(orderId: 'order-1', score: 5),
      isA<Success<void>>(),
    );
  });
}
