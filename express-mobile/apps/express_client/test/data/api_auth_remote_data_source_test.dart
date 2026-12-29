import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:express_client/data/datasources/auth/api_auth_remote_data_source.dart';
import 'package:express_client/data/datasources/auth/invalid_code_exception.dart';
import 'package:express_client/data/datasources/auth/network_exception.dart';
import 'package:express_client/data/datasources/auth/rate_limited_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serveur factice : renvoie la réponse programmée et garde la dernière requête.
class FakeServer implements HttpClientAdapter {
  int status = 200;
  Object? body = <String, dynamic>{};
  bool offline = false;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late ApiAuthRemoteDataSource source;

  setUp(() {
    server = FakeServer();
    source = ApiAuthRemoteDataSource(
      Dio(BaseOptions(baseUrl: 'http://test/api/v1/'))
        ..httpClientAdapter = server,
    );
  });

  const user = {
    'id': 7,
    'account_type': 'client',
    'phone': '+2250708091011',
    'first_name': null,
    'last_name': null,
    'status': 'onboarding',
    'block': null,
  };

  test(
    'demande de code : envoie le numéro et lit le délai de renvoi',
    () async {
      server
        ..status = 202
        ..body = {'expires_in': 300, 'resend_in': 45};
      final challenge = await source.requestOtp('0708091011');
      expect(server.last!.path, 'auth/otp');
      expect(server.last!.data, {
        'phone': '0708091011',
        'account_type': 'client',
      });
      expect(challenge.resendAfter, 45);
    },
  );

  test('trop de demandes (429) : RateLimitedException', () async {
    server
      ..status = 429
      ..body = {'code': 'otp_throttled'};
    expect(
      source.requestOtp('0708091011'),
      throwsA(isA<RateLimitedException>()),
    );
  });

  test('pas de réseau : NetworkException', () async {
    server.offline = true;
    expect(source.requestOtp('0708091011'), throwsA(isA<NetworkException>()));
  });

  test('code vérifié : compte et jeton, numéro sans +225', () async {
    server.body = {'token': 'abc|123', 'user': user};
    final account = await source.verifyOtp(phone: '0708091011', code: '1234');
    expect(account.token, 'abc|123');
    expect(account.id, '7');
    expect(account.phone, '0708091011');
    expect(account.statusCode, 'active');
    expect(account.firstName, '');
    final sent = server.last!.data as Map<String, dynamic>;
    expect(sent['code'], '1234');
    expect(sent['device_name'], isNotEmpty);
  });

  test('code incorrect (422) : InvalidCodeException', () async {
    server
      ..status = 422
      ..body = {
        'message': 'Code incorrect ou expiré.',
        'errors': {
          'code': ['Code incorrect ou expiré.'],
        },
      };
    expect(
      source.verifyOtp(phone: '0708091011', code: '0000'),
      throwsA(isA<InvalidCodeException>()),
    );
  });

  test('compte bloqué : statut et motif lus', () async {
    server.body = {
      'token': 't',
      'user': {
        ...user,
        'status': 'blocked',
        'block': {'label': 'Document expiré'},
      },
    };
    final account = await source.verifyOtp(phone: '0708091011', code: '1234');
    expect(account.statusCode, 'blocked');
    expect(account.blockReason, 'Document expiré');
  });

  test('profil complété : lit l\'enveloppe data', () async {
    server.body = {
      'data': {
        ...user,
        'first_name': 'Awa',
        'last_name': 'Diabaté',
        'status': 'active',
      },
    };
    final account = await source.completeProfile(
      accountId: '7',
      firstName: 'Awa',
      lastName: 'Diabaté',
    );
    expect(server.last!.method, 'PUT');
    expect(server.last!.path, 'client/profile');
    expect(account.firstName, 'Awa');
    expect(account.token, isNull);
  });
}
