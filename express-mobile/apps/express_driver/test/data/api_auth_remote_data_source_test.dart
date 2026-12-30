import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:express_driver/data/datasources/auth/api_auth_remote_data_source.dart';
import 'package:express_driver/data/datasources/auth/invalid_code_exception.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/auth/rate_limited_exception.dart';
import 'package:express_driver/data/datasources/auth/session_expired_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serveur factice : renvoie la réponse programmée et garde la dernière requête.
class FakeServer implements HttpClientAdapter {
  int status = 200;
  Object? body = <String, dynamic>{};
  bool offline = false;
  RequestOptions? last;
  final List<RequestOptions> requests = [];

  /// Réponse propre à un chemin, prioritaire sur [status] et [body].
  final Map<String, (int, Object)> byPath = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    final (code, content) = byPath[options.path] ?? (status, body);
    return ResponseBody.fromString(
      jsonEncode(content),
      code,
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

  Map<String, dynamic> user(String status, {String? first}) => {
    'id': 9,
    'account_type': 'driver',
    'phone': '+2250708091011',
    'first_name': first,
    'last_name': first == null ? null : 'Yao',
    'status': status,
    'block': null,
    'driver': <String, dynamic>{'zone': 'cocody', 'vehicle': 'moto'},
  };

  test('code vérifié : compte, jeton, zone et véhicule', () async {
    server.body = {'token': 't|1', 'user': user('active', first: 'Kouassi')};
    final account = await source.verifyOtp(phone: '0708091011', code: '1234');
    expect(account.token, 't|1');
    expect(account.phone, '0708091011');
    expect(account.statusCode, 'active');
    expect(account.zoneCode, 'cocody');
    expect(account.vehicleCode, 'moto');
    final sent = server.last!.data as Map<String, dynamic>;
    expect(sent['account_type'], 'driver');
  });

  test(
    'dossier en cours : le nom est ignoré pour rouvrir l\'inscription',
    () async {
      server.body = {
        'token': 't',
        'user': user('onboarding', first: 'Kouassi'),
      };
      final account = await source.verifyOtp(phone: '0708091011', code: '1234');
      expect(account.firstName, '');
      expect(account.statusCode, 'pending');
    },
  );

  test('dossier envoyé : statut « en validation »', () async {
    server.body = {'data': user('pending_review', first: 'Kouassi')};
    final account = await source.fetchAccount();
    expect(account.statusCode, 'pending');
    expect(account.firstName, 'Kouassi');
    expect(server.last!.path, 'me');
  });

  test('document refusé : statut et motif lus dans le compte', () async {
    final body = user('pending_review', first: 'Kouassi');
    (body['driver'] as Map<String, dynamic>)['documents'] = [
      {
        'type': 'license',
        'status': 'rejected',
        'rejection_reason': 'Photo floue',
      },
    ];
    server.body = {'data': body};
    final document = (await source.fetchAccount()).documents.single;
    expect(document.typeCode, 'license');
    expect(document.statusCode, 'rejected');
    expect(document.rejectionReason, 'Photo floue');
  });

  test(
    'renvoi d\'un document : envoie le fichier puis relit le compte',
    () async {
      final dir = Directory.systemTemp.createTempSync('express');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/permis.jpg')..writeAsBytesSync([1, 2, 3]);
      server.body = {'data': user('pending_review', first: 'Kouassi')};
      await source.replaceDocument(
        documentCode: 'license',
        photoPath: photo.path,
        expiryDate: '2030-05-09',
      );
      expect(server.requests.map((r) => '${r.method} ${r.path}'), [
        'POST driver/documents/license',
        'GET me',
      ]);
      final form = server.requests.first.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.fields.single.key, 'expires_at');
      expect(form.fields.single.value, '2030-05-09');
    },
  );

  test(
    'document déjà reçu (confirmation perdue) : succès, le compte est relu',
    () async {
      final dir = Directory.systemTemp.createTempSync('express');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/permis.jpg')..writeAsBytesSync([1, 2, 3]);
      server.byPath['driver/documents/license'] = (
        409,
        {'code': 'document_locked', 'message': 'Déjà en vérification.'},
      );
      server.body = {'data': user('pending_review', first: 'Kouassi')};
      final account = await source.replaceDocument(
        documentCode: 'license',
        photoPath: photo.path,
      );
      expect(account.statusCode, 'pending');
      expect(server.last!.path, 'me');
    },
  );

  test('autre refus du document : l’erreur remonte', () async {
    final dir = Directory.systemTemp.createTempSync('express');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/permis.jpg')..writeAsBytesSync([1, 2, 3]);
    server.byPath['driver/documents/license'] = (
      409,
      {'code': 'not_driver', 'message': 'Non.'},
    );
    await expectLater(
      source.replaceDocument(documentCode: 'license', photoPath: photo.path),
      throwsA(isA<DioException>()),
    );
  });

  test('jeton refusé (401) : SessionExpiredException', () async {
    server
      ..status = 401
      ..body = {'message': 'Unauthenticated.'};
    expect(source.fetchAccount(), throwsA(isA<SessionExpiredException>()));
  });

  test('code incorrect (422) : InvalidCodeException', () async {
    server
      ..status = 422
      ..body = {
        'errors': {
          'code': ['Code incorrect ou expiré.'],
        },
      };
    expect(
      source.verifyOtp(phone: '0708091011', code: '0000'),
      throwsA(isA<InvalidCodeException>()),
    );
  });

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
}
