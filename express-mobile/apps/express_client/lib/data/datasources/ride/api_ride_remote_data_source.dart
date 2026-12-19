import 'package:dio/dio.dart';

import '../../mappers/polyline_decoder.dart';
import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/ride/driver_offer_model.dart';
import '../../models/ride/open_ride_model.dart';
import '../../models/ride/tracking_model.dart';
import '../auth/network_exception.dart';
import '../live/live_updates_data_source.dart';
import '../live/polling_live_updates_data_source.dart';
import 'ride_closed_exception.dart';
import 'ride_remote_data_source.dart';

/// Offres et suivi d'une course auprès du serveur Express (API v1).
///
/// Le serveur n'envoie rien de lui-même : on relit la course à intervalle régulier.
class ApiRideRemoteDataSource implements RideRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiRideRemoteDataSource(
    this._dio, {
    this.pollEvery = defaultPoll,
    this.livePollEvery = defaultLivePoll,
    this._live = const PollingLiveUpdatesDataSource(),
  });

  /// Intervalle de relecture par défaut.
  static const Duration defaultPoll = Duration(seconds: 3);

  /// Intervalle quand le temps réel est connecté : filet de sécurité seulement.
  static const Duration defaultLivePoll = Duration(seconds: 10);

  static const int _secondsPerMinute = 60;
  static const Set<String> _openStatuses = {'requested', 'negotiating'};
  static const Set<String> _closedStatuses = {'cancelled', 'disputed'};

  /// Motif envoyé au serveur : obligatoire dès qu'un livreur a été choisi.
  static const String _cancelReason = 'Annulée par le client';

  final Dio _dio;
  final LiveUpdatesDataSource _live;

  /// Délai entre deux relectures.
  final Duration pollEvery;

  /// Délai entre deux relectures quand le temps réel est connecté.
  final Duration livePollEvery;

  Duration get _nextPoll => _live.isLive ? livePollEvery : pollEvery;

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
      final status = '${delivery['status']}';
      if (_closedStatuses.contains(status)) throw RideClosedException(status);
      if (!_openStatuses.contains(status)) return;
      await _live.wait(_nextPoll);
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
      if (_closedStatuses.contains(status)) throw RideClosedException(status);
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
      await _live.wait(_nextPoll);
    }
  }

  @override
  Future<OpenRideModel> open(String orderId) async {
    final d = await _delivery(orderId);
    PlaceModel place(String key) {
      final p = d[key] as Map<String, dynamic>;
      return PlaceModel(
        id: '$key-$orderId',
        name: p['address'] as String? ?? '',
        area: '',
        latitude: (p['lat'] as num).toDouble(),
        longitude: (p['lng'] as num).toDouble(),
      );
    }

    final driver = d['driver'] as Map<String, dynamic>?;
    final price = ((d['final_price'] ?? d['proposed_price']) as num).toInt();
    return OpenRideModel(
      orderId: orderId,
      statusCode: '${d['status']}',
      pickup: place('pickup'),
      dropoff: place('dropoff'),
      path: PolylineDecoder.decode(d['polyline'] as String? ?? ''),
      price: price,
      driver: driver == null
          ? null
          : DriverOfferModel(
              id: 'chosen-$orderId',
              driverName: driver['name'] as String? ?? '',
              rating: (driver['rating'] as num?)?.toDouble() ?? 0,
              vehicleCode: driver['vehicle'] as String? ?? 'moto',
              etaMinutes: _minutes(driver['eta_s']),
              price: price,
            ),
    );
  }

  @override
  Future<void> cancel(String orderId) => _post(
    'client/deliveries/$orderId/cancel',
    data: const {'reason': _cancelReason},
  );

  @override
  Future<void> rateDriver({required String orderId, required int score}) async {
    try {
      await _post('client/deliveries/$orderId/rating', data: {'score': score});
    } on DioException catch (e) {
      // Une note déjà enregistrée (double appui, nouvel essai) n'est pas une erreur.
      final body = e.response?.data;
      if (body is Map && body['code'] == 'already_rated') return;
      rethrow;
    }
  }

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

  Future<void> _post(String path, {Map<String, dynamic>? data}) async {
    try {
      await _dio.post<void>(path, data: data);
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
