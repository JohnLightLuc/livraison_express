import 'dart:async';

import 'package:dio/dio.dart';

import '../../mappers/polyline_decoder.dart';
import '../../models/job/delivery_proof_model.dart';
import '../../models/job/driver_availability_model.dart';
import '../../models/job/geo_point_model.dart';
import '../../models/job/job_progress_model.dart';
import '../../models/job/job_request_model.dart';
import '../../models/job/ongoing_job_model.dart';
import '../auth/network_exception.dart';
import '../live/live_updates_data_source.dart';
import '../live/polling_live_updates_data_source.dart';
import 'dispatch_remote_data_source.dart';
import 'offer_not_chosen_exception.dart';
import 'position_data_source.dart';
import 'ride_closed_exception.dart';
import 'too_far_exception.dart';

/// Distribution des courses auprès du serveur Express (API v1).
///
/// Les demandes sont relues à intervalle régulier avec la position du livreur ;
/// un signal temps réel (Reverb ou push) avance la relecture.
class ApiDispatchRemoteDataSource implements DispatchRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiDispatchRemoteDataSource(
    this._dio,
    this._position, {
    this.pollEvery = defaultPoll,
    this.livePollEvery = defaultLivePoll,
    this._live = const PollingLiveUpdatesDataSource(),
  });

  /// Intervalle de relecture par défaut.
  static const Duration defaultPoll = Duration(seconds: 4);

  /// Intervalle quand le temps réel est connecté : la relecture n'est plus
  /// qu'un filet de sécurité (et la position reste fraîche pour l'attribution).
  static const Duration defaultLivePoll = Duration(seconds: 10);

  static const int _metersPerKm = 1000;
  static const int _defaultChooseSeconds = 120;
  static const int _conflict = 409;
  static const int _serverError = 500;
  static const Set<String> _closedStatuses = {'cancelled', 'disputed'};
  static const int _secondsPerMinute = 60;
  static const Set<String> _chosenStatuses = {
    'accepted',
    'to_pickup',
    'picked_up',
    'delivering',
  };

  final Dio _dio;
  final PositionDataSource _position;
  final LiveUpdatesDataSource _live;

  /// Délai entre deux relectures.
  final Duration pollEvery;

  /// Délai entre deux relectures quand le temps réel est connecté.
  final Duration livePollEvery;

  Duration get _nextPoll => _live.isLive ? livePollEvery : pollEvery;

  final Map<String, String> _stages = {};

  /// Numéro de l'écoute en cours.
  int _generation = 0;

  @override
  Stream<JobRequestModel> watchRequests({required bool insulatedBag}) {
    // Une nouvelle écoute remplace la précédente : l'ancienne boucle s'arrête
    // sans repasser le livreur hors ligne.
    final generation = ++_generation;
    var listening = true;
    bool current() => listening && generation == _generation;
    late final StreamController<JobRequestModel> controller;

    Future<void> run() async {
      try {
        final here = await _position.current();
        if (!current()) return;
        await _send(
          () => _dio.put<void>(
            'driver/availability',
            data: {
              'online': true,
              'lat': here.latitude,
              'lng': here.longitude,
              'insulated_bag': insulatedBag,
            },
          ),
        );
        while (current()) {
          final requests = await _readRequests();
          if (!current()) break;
          for (final request in requests) {
            controller.add(request);
          }
          // Reverb ou la push réveillent tout de suite ; sinon, relecture au délai.
          await _live.wait(_nextPoll);
          if (!current()) break;
          await _locate();
        }
      } on Object catch (error, stack) {
        if (current()) {
          listening = false;
          controller.addError(error, stack);
          unawaited(controller.close());
          // L'écoute s'arrête : le serveur ne doit plus proposer de course.
          await _goOffline();
        }
      } finally {
        if (current()) await controller.close();
      }
    }

    controller = StreamController<JobRequestModel>(
      onListen: run,
      onCancel: () async {
        if (!listening) return;
        final replaced = generation != _generation;
        listening = false;
        if (!replaced) await _goOffline();
      },
    );
    return controller.stream;
  }

  /// Demandes sans offre envoyée ; une coupure ou une panne passagère du
  /// serveur donne une liste vide et la boucle continue.
  Future<List<JobRequestModel>> _readRequests() async {
    try {
      final data = await _send(
        () => _dio.get<Map<String, dynamic>>('driver/requests'),
      );
      return [
        for (final item in data['data'] as List<dynamic>? ?? const [])
          // Une offre déjà envoyée attend le choix du client.
          if ((item as Map<String, dynamic>)['my_offer'] == null)
            _request(item),
      ];
    } on NetworkException {
      return const [];
    } on DioException catch (e) {
      if ((e.response?.statusCode ?? 0) >= _serverError) return const [];
      rethrow;
    }
  }

  @override
  Future<DriverAvailabilityModel> availability() async {
    final data = await _send(() => _dio.get<Map<String, dynamic>>('me'));
    final driver =
        (data['data'] as Map<String, dynamic>?)?['driver']
            as Map<String, dynamic>?;
    return DriverAvailabilityModel(
      online: driver?['is_online'] == true,
      hasInsulatedBag: driver?['has_insulated_bag'] == true,
    );
  }

  @override
  Future<OngoingJobModel?> ongoing() async {
    final data = await _send(
      () => _dio.get<Map<String, dynamic>>(
        'driver/deliveries',
        queryParameters: const {'state': 'ongoing'},
      ),
    );
    final items = data['data'] as List<dynamic>? ?? const [];
    if (items.isEmpty) return null;
    final d = items.first as Map<String, dynamic>;
    final id = '${d['id']}';
    var status = '${d['status']}';
    if (status == 'accepted') {
      await _send(() => _dio.post<void>('driver/deliveries/$id/start'));
      status = 'to_pickup';
    }
    // Colis récupéré mais départ non signalé : seul le départ reste à envoyer.
    _stages[id] = switch (status) {
      'to_pickup' || 'picked_up' => status,
      _ => 'to_dropoff',
    };
    final price = ((d['final_price'] ?? d['proposed_price']) as num).toInt();
    return OngoingJobModel(
      request: _request({...d, 'price': price, 'respond_in_s': 0}),
      progress: JobProgressModel(
        stageCode: status == 'to_pickup' ? 'to_pickup' : 'to_dropoff',
        requiresCode: d['requires_code'] == true,
        requiresPhoto: d['requires_photo'] == true,
      ),
      price: price,
    );
  }

  @override
  Future<void> accept({required String requestId, required int price}) async {
    final offer = await _send(
      () => _dio.post<Map<String, dynamic>>(
        'driver/requests/$requestId/offers',
        data: {'price': price},
      ),
    );
    // Le client peut choisir jusqu'à la fin de son délai de choix, pas seulement
    // jusqu'à la fin du délai de réponse du livreur.
    final chooseIn =
        ((offer['data'] as Map<String, dynamic>?)?['choose_in_s'] as num?)
            ?.toInt() ??
        _defaultChooseSeconds;
    final deadline = DateTime.now().add(Duration(seconds: chooseIn));
    while (true) {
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
      // Une dernière relecture après l'échéance couvre un choix de dernière seconde.
      if (DateTime.now().isAfter(deadline)) break;
      await _live.wait(_nextPoll);
    }
    throw const OfferNotChosenException();
  }

  @override
  Future<JobProgressModel> advance(
    String jobId, {
    DeliveryProofModel? proof,
  }) async {
    try {
      return await _advance(jobId, proof);
    } on DioException catch (e) {
      // Refus pour statut : la course a peut-être été annulée par le client entre-temps.
      final body = e.response?.data;
      if (body is Map && body['code'] == 'too_far') {
        throw TooFarException(
          distanceMeters: (body['distance_m'] as num?)?.toInt() ?? 0,
          maximumMeters: (body['maximum_m'] as num?)?.toInt() ?? 0,
        );
      }
      if (e.response?.statusCode == _conflict) {
        final delivery = await _find(jobId);
        final status = '${delivery?['status']}';
        if (delivery == null || _closedStatuses.contains(status)) {
          _stages.remove(jobId);
          throw RideClosedException(status);
        }
      }
      rethrow;
    }
  }

  Future<JobProgressModel> _advance(
    String jobId,
    DeliveryProofModel? proof,
  ) async {
    final stage = _stages[jobId] ?? 'to_pickup';
    if (stage == 'to_pickup' || stage == 'picked_up') {
      if (stage == 'to_pickup') {
        await _send(() => _dio.post<void>('driver/deliveries/$jobId/pickup'));
      }
      final departed = await _send(
        () =>
            _dio.post<Map<String, dynamic>>('driver/deliveries/$jobId/depart'),
      );
      _stages[jobId] = 'to_dropoff';
      final delivery = departed['data'] as Map<String, dynamic>? ?? const {};
      return JobProgressModel(
        stageCode: 'to_dropoff',
        requiresCode: delivery['requires_code'] == true,
        requiresPhoto: delivery['requires_photo'] == true,
      );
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

  @override
  Future<void> rateClient({required String jobId, required int score}) async {
    try {
      await _send(
        () => _dio.post<void>(
          'driver/deliveries/$jobId/rating',
          data: {'score': score},
        ),
      );
    } on DioException catch (e) {
      // Une note déjà enregistrée (double appui, nouvel essai) n'est pas une erreur.
      final body = e.response?.data;
      if (body is Map && body['code'] == 'already_rated') return;
      rethrow;
    }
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
      path: PolylineDecoder.decode(r['polyline'] as String? ?? ''),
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
    await _position.release();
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
