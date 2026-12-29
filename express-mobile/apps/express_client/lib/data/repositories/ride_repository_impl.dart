import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/ride/driver_offer.dart';
import '../../domain/entities/ride/open_ride.dart';
import '../../domain/entities/ride/tracking_snapshot.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/ride/ride_closed_exception.dart';
import '../datasources/ride/ride_remote_data_source.dart';
import '../mappers/driver_offer_mapper.dart';
import '../mappers/open_ride_mapper.dart';
import '../mappers/tracking_mapper.dart';
import '../models/order/geo_point_model.dart';

/// Implémentation de [RideRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: RideRepository)
class RideRepositoryImpl implements RideRepository {
  /// Crée le repository.
  const RideRepositoryImpl(this._remote);

  final RideRemoteDataSource _remote;

  @override
  Stream<Result<List<DriverOffer>>> watchOffers({
    required String orderId,
    required int price,
  }) => _guardStream(
    _remote
        .watchOffers(orderId: orderId, price: price)
        .map((models) => models.map(DriverOfferMapper.toEntity).toList()),
  );

  @override
  Future<Result<void>> acceptOffer({
    required String orderId,
    required String offerId,
  }) => _guard(() => _remote.acceptOffer(orderId: orderId, offerId: offerId));

  @override
  Stream<Result<TrackingSnapshot>> watchTracking({
    required String orderId,
    required List<GeoPoint> path,
  }) => _guardStream(
    _remote
        .watchTracking(
          orderId: orderId,
          path: [for (final p in path) GeoPointModel(p.latitude, p.longitude)],
        )
        .map(TrackingMapper.toEntity),
  );

  @override
  Future<Result<OpenRide>> open(String orderId) =>
      _guard(() async => OpenRideMapper.toEntity(await _remote.open(orderId)));

  @override
  Future<Result<void>> cancel(String orderId) =>
      _guard(() => _remote.cancel(orderId));

  @override
  Future<Result<void>> rateDriver({
    required String orderId,
    required int score,
  }) => _guard(() => _remote.rateDriver(orderId: orderId, score: score));

  Stream<Result<T>> _guardStream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Success(value);
      }
    } on NetworkException {
      yield const ErrorResult(NetworkFailure());
    } on RideClosedException catch (e) {
      yield ErrorResult(RideClosedFailure(e.status));
    } catch (_) {
      yield const ErrorResult(UnknownFailure());
    }
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
