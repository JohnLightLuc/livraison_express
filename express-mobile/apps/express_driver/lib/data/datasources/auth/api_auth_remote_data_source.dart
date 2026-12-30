import 'package:dio/dio.dart';

import '../../models/auth/account_model.dart';
import '../../models/auth/driver_document_model.dart';
import '../../models/auth/otp_challenge_model.dart';
import 'auth_remote_data_source.dart';
import 'invalid_code_exception.dart';
import 'network_exception.dart';
import 'rate_limited_exception.dart';
import 'session_expired_exception.dart';

/// Authentification et inscription du livreur auprès du serveur Express (API v1).
class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiAuthRemoteDataSource(this._dio);

  static const String _accountType = 'driver';
  static const String _deviceName = 'Express livreur';
  static const String _countryPrefix = '+225';
  static const String _documentLocked = 'document_locked';
  static const int _accountReads = 3;
  static const Duration _accountReadRetry = Duration(seconds: 1);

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
  Future<AccountModel> submitApplication({
    required String accountId,
    required String firstName,
    required String lastName,
    required String zoneCode,
    required String vehicleCode,
    required Map<String, String> documentPaths,
    required Map<String, String> expiryDates,
  }) async {
    await _call(
      () => _dio.put<Map<String, dynamic>>(
        'driver/profile',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'zone': zoneCode,
          'vehicle': vehicleCode,
        },
      ),
    );
    for (final entry in documentPaths.entries) {
      await _uploadDocument(entry.key, entry.value, expiryDates[entry.key]);
    }
    final data = await _call(
      () => _dio.post<Map<String, dynamic>>('driver/submission'),
    );
    return _account(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<AccountModel> replaceDocument({
    required String documentCode,
    required String photoPath,
    String? expiryDate,
  }) async {
    try {
      await _uploadDocument(documentCode, photoPath, expiryDate);
    } on DioException catch (e) {
      // Déjà reçu : un envoi précédent a abouti mais sa confirmation s'est perdue.
      final body = e.response?.data;
      if (body is! Map || body['code'] != _documentLocked) rethrow;
    }
    // Le document est envoyé : une relecture manquée ne doit pas passer pour un échec.
    for (var attempt = 1; ; attempt++) {
      try {
        return await fetchAccount();
      } on NetworkException {
        if (attempt >= _accountReads) rethrow;
        await Future<void>.delayed(_accountReadRetry);
      }
    }
  }

  /// Le serveur valide les dossiers lui-même : on relit simplement le statut.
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

  Future<void> _uploadDocument(String code, String path, String? expiry) =>
      _call(
        () async => _dio.post<Map<String, dynamic>>(
          'driver/documents/$code',
          data: FormData.fromMap({
            'file': await MultipartFile.fromFile(path),
            'expires_at': ?expiry,
          }),
        ),
      );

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
    final driver = user['driver'] as Map<String, dynamic>?;
    final phone = '${user['phone']}';
    final status = '${user['status']}';
    // Dossier pas encore envoyé : on ne garde pas le nom, ce qui rouvre l'inscription.
    final draft = status == 'onboarding';
    return AccountModel(
      id: '${user['id']}',
      phone: phone.startsWith(_countryPrefix)
          ? phone.substring(_countryPrefix.length)
          : phone,
      statusCode: switch (status) {
        'blocked' => 'blocked',
        'active' => 'active',
        _ => 'pending',
      },
      firstName: draft ? '' : user['first_name'] as String? ?? '',
      lastName: draft ? '' : user['last_name'] as String? ?? '',
      zoneCode: driver?['zone'] as String?,
      vehicleCode: driver?['vehicle'] as String?,
      blockReason: block?['label'] as String?,
      token: token,
      agencyCode: driver?['code'] as String?,
      documents: [
        for (final document
            in driver?['documents'] as List<dynamic>? ?? const [])
          DriverDocumentModel.fromJson(document as Map<String, dynamic>),
      ],
    );
  }
}
