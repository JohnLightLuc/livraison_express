import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/ride/driver_offer.dart';
import '../../domain/entities/ride/tracking_snapshot.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/ride/ride_remote_data_source.dart';
import '../mappers/driver_offer_mapper.dart';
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
  Future<Result<void>> cancel(String orderId) =>
      _guard(() => _remote.cancel(orderId));

  Stream<Result<T>> _guardStream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Success(value);
      }
    } on NetworkException {
      yield const ErrorResult(NetworkFailure());
    } catch (_) {
      yield const ErrorResult(UnknownFailure());
    }
  }

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
