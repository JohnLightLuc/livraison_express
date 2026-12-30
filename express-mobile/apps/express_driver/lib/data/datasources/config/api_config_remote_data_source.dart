import 'package:dio/dio.dart';

import '../../models/config/driver_config_model.dart';
import '../auth/network_exception.dart';
import 'config_remote_data_source.dart';

/// Réglages lus auprès du serveur Express (API v1).
class ApiConfigRemoteDataSource implements ConfigRemoteDataSource {
  /// Crée la source.
  const ApiConfigRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<DriverConfigModel> read() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('driver/config');
      return DriverConfigModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
