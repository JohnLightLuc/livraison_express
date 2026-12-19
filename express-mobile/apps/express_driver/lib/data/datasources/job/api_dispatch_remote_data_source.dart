import 'package:dio/dio.dart';

import '../../models/job/delivery_proof_model.dart';
import '../../models/job/geo_point_model.dart';
import '../../models/job/job_progress_model.dart';
import '../../models/job/job_request_model.dart';
import '../auth/network_exception.dart';
import 'dispatch_remote_data_source.dart';
import 'offer_not_chosen_exception.dart';
import 'position_data_source.dart';

/// Distribution des courses auprès du serveur Express (API v1).
///
/// Le serveur n'envoie rien de lui-même : on relit les demandes à intervalle
/// régulier, en envoyant la position du livreur.
class ApiDispatchRemoteDataSource implements DispatchRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiDispatchRemoteDataSource(
    this._dio,
    this._position, {
    this.pollEvery = defaultPoll,
  });

  /// Intervalle de relecture par défaut.
  static const Duration defaultPoll = Duration(seconds: 4);

  static const int _metersPerKm = 1000;
  static const int _secondsPerMinute = 60;
  static const Set<String> _chosenStatuses = {
    'accepted',
    'to_pickup',
    'picked_up',
    'delivering',
  };

  final Dio _dio;
  final PositionDataSource _position;

  /// Délai entre deux relectures.
  final Duration pollEvery;

  final Map<String, DateTime> _deadlines = {};
  final Map<String, String> _stages = {};

  @override
  Stream<JobRequestModel> watchRequests() async* {
    final here = await _position.current();
    await _send(
      () => _dio.put<void>(
        'driver/availability',
        data: {'online': true, 'lat': here.latitude, 'lng': here.longitude},
      ),
    );
    try {
      while (true) {
        final data = await _send(
          () => _dio.get<Map<String, dynamic>>('driver/requests'),
        );
        for (final item in data['data'] as List<dynamic>) {
          final request = item as Map<String, dynamic>;
          // Une offre déjà envoyée attend le choix du client.
          if (request['my_offer'] != null) continue;
          final model = _request(request);
          _deadlines[model.id] = DateTime.now().add(
            Duration(seconds: model.expiresInSeconds),
          );
          yield model;
        }
        await Future<void>.delayed(pollEvery);
        await _locate();
      }
    } finally {
      await _goOffline();
    }
  }

  @override
  Future<void> accept({required String requestId, required int price}) async {
    await _send(
      () => _dio.post<void>(
        'driver/requests/$requestId/offers',
        data: {'price': price},
      ),
    );
    final deadline =
        _deadlines[requestId] ?? DateTime.now().add(const Duration(minutes: 2));
    while (DateTime.now().isBefore(deadline)) {
      final delivery = await _find(requestId);
      if (delivery != null && _chosenStatuses.contains(delivery['status'])) {
        if (delivery['status'] == 'accepted') {
          await _send(
            () => _dio.post<void>('driver/deliveries/$requestId/start'),
          );
        }
        _stages[requestId] = 'to_pickup';
        return;
      }
      await Future<void>.delayed(pollEvery);
    }
    throw const OfferNotChosenException();
  }

  @override
  Future<JobProgressModel> advance(
    String jobId, {
    DeliveryProofModel? proof,
  }) async {
    final stage = _stages[jobId] ?? 'to_pickup';
    if (stage == 'to_pickup') {
      await _send(() => _dio.post<void>('driver/deliveries/$jobId/pickup'));
      await _send(() => _dio.post<void>('driver/deliveries/$jobId/depart'));
      _stages[jobId] = 'to_dropoff';
      return const JobProgressModel(stageCode: 'to_dropoff');
    }
    final here = await _position.current();
    final photo = proof?.photoPath;
    final code = proof?.code;
    final data = await _send(
      () async => _dio.post<Map<String, dynamic>>(
        'driver/deliveries/$jobId/deliver',
        data: FormData.fromMap({
          'lat': here.latitude,
          'lng': here.longitude,
          if (code != null && code.isNotEmpty) 'code': code,
          if (photo != null) 'photo': await MultipartFile.fromFile(photo),
        }),
      ),
    );
    _stages.remove(jobId);
    final settlement =
        (data['data'] as Map<String, dynamic>)['settlement']
            as Map<String, dynamic>?;
    return JobProgressModel(
      stageCode: 'delivered',
      cashCollected: (settlement?['cash'] as num?)?.toInt(),
      commission: (settlement?['fee'] as num?)?.toInt(),
    );
  }

  JobRequestModel _request(Map<String, dynamic> r) {
    final pickup = r['pickup'] as Map<String, dynamic>;
    final dropoff = r['dropoff'] as Map<String, dynamic>;
    final price = (r['price'] as num).toInt();
    return JobRequestModel(
      id: '${r['id']}',
      pickupName: pickup['address'] as String? ?? '',
      dropoffName: dropoff['address'] as String? ?? '',
      pickup: GeoPointModel(
        (pickup['lat'] as num).toDouble(),
        (pickup['lng'] as num).toDouble(),
      ),
      dropoff: GeoPointModel(
        (dropoff['lat'] as num).toDouble(),
        (dropoff['lng'] as num).toDouble(),
      ),
      distanceKm: (r['distance_m'] as num) / _metersPerKm,
      durationMinutes: ((r['duration_s'] as num) / _secondsPerMinute).ceil(),
      clientPrice: price,
      needsInsulatedBag: r['needs_insulated_bag'] == true,
      expiresInSeconds: (r['respond_in_s'] as num).toInt(),
      minPrice: (r['min_price'] as num?)?.toInt(),
      maxPrice: (r['max_price'] as num?)?.toInt(),
      priceStep: (r['price_step'] as num?)?.toInt(),
    );
  }

  Future<Map<String, dynamic>?> _find(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'driver/deliveries/$id',
      );
      return response.data!['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) return null;
      if (status == null) throw const NetworkException();
      rethrow;
    }
  }

  Future<void> _locate() async {
    try {
      final here = await _position.current();
      await _dio.put<void>(
        'driver/location',
        data: {'lat': here.latitude, 'lng': here.longitude},
      );
    } on Object {
      // Une position manquée n'interrompt pas la distribution.
    }
  }

  Future<void> _goOffline() async {
    try {
      await _dio.put<void>('driver/availability', data: {'online': false});
    } on Object {
      // Le serveur retire de lui-même un livreur dont la position n'est plus mise à jour.
    }
  }

  Future<Map<String, dynamic>> _send<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      final data = (await request()).data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
