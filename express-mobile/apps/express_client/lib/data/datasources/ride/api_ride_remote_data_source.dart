import 'package:dio/dio.dart';

import '../../models/order/geo_point_model.dart';
import '../../models/ride/driver_offer_model.dart';
import '../../models/ride/tracking_model.dart';
import '../auth/network_exception.dart';
import 'ride_remote_data_source.dart';

/// Offres et suivi d'une course auprès du serveur Express (API v1).
///
/// Le serveur n'envoie rien de lui-même : on relit la course à intervalle régulier.
class ApiRideRemoteDataSource implements RideRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiRideRemoteDataSource(this._dio, {this.pollEvery = defaultPoll});

  /// Intervalle de relecture par défaut.
  static const Duration defaultPoll = Duration(seconds: 3);

  static const int _secondsPerMinute = 60;
  static const Set<String> _openStatuses = {'requested', 'negotiating'};
  static const Set<String> _closedStatuses = {'cancelled', 'disputed'};

  final Dio _dio;

  /// Délai entre deux relectures.
  final Duration pollEvery;

  @override
  Stream<List<DriverOfferModel>> watchOffers({
    required String orderId,
    required int price,
  }) async* {
    String? last;
    while (true) {
      final delivery = await _delivery(orderId);
      final offers = [
        for (final o in delivery['offers'] as List<dynamic>? ?? const [])
          _offer(o as Map<String, dynamic>),
      ];
      final signature = offers.map((o) => '${o.id}:${o.price}').join(',');
      if (signature != last) {
        last = signature;
        yield offers;
      }
      if (!_openStatuses.contains(delivery['status'])) return;
      await Future<void>.delayed(pollEvery);
    }
  }

  @override
  Future<void> acceptOffer({
    required String orderId,
    required String offerId,
  }) => _post('client/deliveries/$orderId/offers/$offerId/accept');

  @override
  Stream<TrackingModel> watchTracking({
    required String orderId,
    required List<GeoPointModel> path,
  }) async* {
    String? last;
    while (true) {
      final delivery = await _delivery(orderId);
      final status = '${delivery['status']}';
      if (_closedStatuses.contains(status)) return;
      final tracking = _tracking(delivery, status);
      if (tracking != null) {
        final signature =
            '${tracking.stageCode}:${tracking.position.latitude}:'
            '${tracking.position.longitude}:${tracking.etaMinutes}';
        if (signature != last) {
          last = signature;
          yield tracking;
        }
      }
      if (status == 'delivered') return;
      await Future<void>.delayed(pollEvery);
    }
  }

  @override
  Future<void> cancel(String orderId) =>
      _post('client/deliveries/$orderId/cancel');

  DriverOfferModel _offer(Map<String, dynamic> o) {
    final driver = o['driver'] as Map<String, dynamic>;
    return DriverOfferModel(
      id: '${o['id']}',
      driverName: driver['name'] as String? ?? '',
      rating: (driver['rating'] as num?)?.toDouble() ?? 0,
      vehicleCode: driver['vehicle'] as String? ?? 'moto',
      etaMinutes: _minutes(o['pickup_eta_s']),
      price: (o['price'] as num).toInt(),
    );
  }

  TrackingModel? _tracking(Map<String, dynamic> delivery, String status) {
    final stage = switch (status) {
      'accepted' || 'to_pickup' => 'to_pickup',
      'picked_up' => 'picked_up',
      'delivering' => 'delivering',
      'delivered' => 'delivered',
      _ => null,
    };
    if (stage == null) return null;
    final driver = delivery['driver'] as Map<String, dynamic>?;
    final position = driver?['position'] as Map<String, dynamic>?;
    final at = position ?? delivery['pickup'] as Map<String, dynamic>;
    return TrackingModel(
      stageCode: stage,
      position: GeoPointModel(
        (at['lat'] as num).toDouble(),
        (at['lng'] as num).toDouble(),
      ),
      etaMinutes: _minutes(driver?['eta_s']),
    );
  }

  int _minutes(Object? seconds) =>
      seconds is num ? (seconds / _secondsPerMinute).ceil() : 0;

  Future<Map<String, dynamic>> _delivery(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'client/deliveries/$id',
      );
      return response.data!['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }

  Future<void> _post(String path) async {
    try {
      await _dio.post<void>(path);
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
