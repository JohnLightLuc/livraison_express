import 'package:dio/dio.dart';

import '../../models/support/support_contacts_model.dart';
import '../auth/network_exception.dart';
import 'support_remote_data_source.dart';

/// Coordonnées lues dans `GET client/config` (API v1).
class ApiSupportRemoteDataSource implements SupportRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base.
  const ApiSupportRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<SupportContactsModel> read() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('client/config');
      return SupportContactsModel.fromConfigJson(response.data ?? const {});
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }
}
