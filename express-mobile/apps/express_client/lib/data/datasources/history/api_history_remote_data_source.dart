import 'package:dio/dio.dart';

import '../../models/history/active_rides_model.dart';
import '../../models/history/past_ride_model.dart';
import '../../models/history/ride_history_page_model.dart';
import '../auth/network_exception.dart';
import '../live/live_updates_data_source.dart';
import '../live/polling_live_updates_data_source.dart';
import 'history_remote_data_source.dart';

/// Historique paginé du serveur Express (`GET client/deliveries?page=n`).
class ApiHistoryRemoteDataSource implements HistoryRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiHistoryRemoteDataSource(
    this._dio, {
    this._live = const PollingLiveUpdatesDataSource(),
    this.activeEvery = defaultActiveEvery,
  });

  /// Délai maximal entre deux relectures des courses en cours.
  static const Duration defaultActiveEvery = Duration(seconds: 15);

  final Dio _dio;
  final LiveUpdatesDataSource _live;

  /// Délai maximal entre deux relectures des courses en cours.
  final Duration activeEvery;

  @override
  Stream<ActiveRidesModel> watchActive() async* {
    while (true) {
      final body = await _get({'state': 'ongoing'});
      yield ActiveRidesModel(
        canOrder: body['can_order'] != false,
        rides: [
          for (final item in body['data'] as List<dynamic>)
            _ride(item as Map<String, dynamic>),
        ],
      );
      await _live.wait(activeEvery);
    }
  }

  Future<Map<String, dynamic>> _get(Map<String, dynamic> query) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'client/deliveries',
        queryParameters: query,
      );
      return response.data!;
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }

  @override
  Future<RideHistoryPageModel> page(int page) async {
    final body = await _get({'page': page});
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    return RideHistoryPageModel(
      page: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
      rides: [
        for (final item in body['data'] as List<dynamic>)
          _ride(item as Map<String, dynamic>),
      ],
    );
  }

  PastRideModel _ride(Map<String, dynamic> d) {
    final pickup = d['pickup'] as Map<String, dynamic>? ?? const {};
    final dropoff = d['dropoff'] as Map<String, dynamic>? ?? const {};
    return PastRideModel(
      id: '${d['id']}',
      statusCode: '${d['status']}',
      pickupName: pickup['address'] as String? ?? '',
      dropoffName: dropoff['address'] as String? ?? '',
      price: ((d['final_price'] ?? d['proposed_price'] ?? 0) as num).toInt(),
      createdAt:
          DateTime.tryParse('${d['created_at']}')?.toLocal() ?? DateTime.now(),
      counterpartName:
          (d['driver'] as Map<String, dynamic>?)?['name'] as String?,
      myRating: (d['my_rating'] as num?)?.toInt(),
    );
  }
}
