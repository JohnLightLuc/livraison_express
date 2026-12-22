import 'package:dio/dio.dart';

import '../auth/network_exception.dart';
import 'device_remote_data_source.dart';

/// Téléphones enregistrés auprès du serveur Express (API v1).
class ApiDeviceRemoteDataSource implements DeviceRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiDeviceRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> register({required String token, required String platform}) =>
      _send(
        () => _dio.put<void>(
          'devices',
          data: {'token': token, 'platform': platform},
        ),
      );

  @override
  Future<void> unregister(String token) =>
      _send(() => _dio.delete<void>('devices', data: {'token': token}));

  Future<void> _send(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
