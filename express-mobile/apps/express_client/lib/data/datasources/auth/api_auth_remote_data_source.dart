import 'package:dio/dio.dart';

import '../../models/auth/account_model.dart';
import '../../models/auth/otp_challenge_model.dart';
import 'auth_remote_data_source.dart';
import 'invalid_code_exception.dart';
import 'network_exception.dart';
import 'rate_limited_exception.dart';
import 'session_expired_exception.dart';

/// Authentification auprès du serveur Express (API v1, code SMS à 4 chiffres).
class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiAuthRemoteDataSource(this._dio);

  static const String _accountType = 'client';
  static const String _deviceName = 'Express client';
  static const String _countryPrefix = '+225';

  final Dio _dio;

  @override
  Future<OtpChallengeModel> requestOtp(String phone) async {
    final data = await _call(
      () => _dio.post<Map<String, dynamic>>(
        'auth/otp',
        data: {'phone': phone, 'account_type': _accountType},
      ),
    );
    return OtpChallengeModel(
      phone: phone,
      resendAfter: (data['resend_in'] as num?)?.toInt() ?? 60,
    );
  }

  @override
  Future<AccountModel> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final data = await _call(
      () => _dio.post<Map<String, dynamic>>(
        'auth/otp/verify',
        data: {
          'phone': phone,
          'account_type': _accountType,
          'code': code,
          'device_name': _deviceName,
        },
      ),
      invalidIs: const InvalidCodeException(),
    );
    return _account(
      data['user'] as Map<String, dynamic>,
      token: data['token'] as String,
    );
  }

  @override
  Future<AccountModel> completeProfile({
    required String accountId,
    required String firstName,
    required String lastName,
  }) async {
    final data = await _call(
      () => _dio.put<Map<String, dynamic>>(
        'client/profile',
        data: {'first_name': firstName, 'last_name': lastName},
      ),
    );
    return _account(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<AccountModel> fetchAccount() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('me');
      return _account(response.data!['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401) throw const SessionExpiredException();
      if (status == null) throw const NetworkException();
      rethrow;
    }
  }

  @override
  Future<void> revokeSession() async {
    try {
      await _dio.delete<void>('auth/token');
    } on DioException {
      // Le jeton local est de toute façon effacé : une erreur réseau n'empêche pas la déconnexion.
    }
  }

  Future<Map<String, dynamic>> _call(
    Future<Response<Map<String, dynamic>>> Function() request, {
    Exception? invalidIs,
  }) async {
    try {
      final response = await request();
      return response.data ?? const {};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 429) throw const RateLimitedException();
      if (status == 422 && invalidIs != null) throw invalidIs;
      if (status == null) throw const NetworkException();
      rethrow;
    }
  }

  AccountModel _account(Map<String, dynamic> user, {String? token}) {
    final block = user['block'] as Map<String, dynamic>?;
    final phone = '${user['phone']}';
    return AccountModel(
      id: '${user['id']}',
      phone: phone.startsWith(_countryPrefix)
          ? phone.substring(_countryPrefix.length)
          : phone,
      statusCode: _statusCode('${user['status']}'),
      firstName: user['first_name'] as String? ?? '',
      lastName: user['last_name'] as String? ?? '',
      blockReason: block?['label'] as String?,
      token: token,
    );
  }

  /// Le serveur distingue « inscription en cours » ; côté client, un profil
  /// vide suffit à ouvrir l'écran d'inscription.
  String _statusCode(String status) => switch (status) {
    'blocked' => 'blocked',
    'pending_review' => 'pending',
    _ => 'active',
  };
}
