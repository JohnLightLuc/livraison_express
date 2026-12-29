import 'package:dio/dio.dart';

import '../../models/history/past_ride_model.dart';
import '../../models/history/ride_history_page_model.dart';
import '../auth/network_exception.dart';
import 'history_remote_data_source.dart';

/// Historique paginé du serveur Express (`GET driver/deliveries?page=n`).
class ApiHistoryRemoteDataSource implements HistoryRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  const ApiHistoryRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<RideHistoryPageModel> page(int page) async {
    final Map<String, dynamic> body;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'driver/deliveries',
        queryParameters: {'page': page},
      );
      body = response.data!;
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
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
          (d['client'] as Map<String, dynamic>?)?['first_name'] as String?,
      myRating: (d['my_rating'] as num?)?.toInt(),
    );
  }
}
