import 'package:dio/dio.dart';
import 'package:express_driver/data/local/memory_session_store.dart';
import 'package:express_driver/data/local/session_guard.dart';
import 'package:express_driver/data/models/auth/account_model.dart';
import 'package:express_driver/di/bearer_token_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

void main() {
  late RoutedServer server;
  late MemorySessionStore store;
  late SessionGuard guard;
  late Dio dio;

  setUp(() async {
    server = RoutedServer();
    store = MemorySessionStore();
    guard = SessionGuard();
    await store.write(
      const AccountModel(
        id: '1',
        phone: '0700000001',
        statusCode: 'active',
        token: 'jeton-mort',
      ),
    );
    dio = server.dio()..interceptors.add(BearerTokenInterceptor(store, guard));
  });

  test('ajoute le jeton puis ferme la session sur un 401', () async {
    server.on('GET me', {'message': 'Unauthenticated.'}, status: 401);
    var expired = 0;
    guard.expired.listen((_) => expired++);
    await expectLater(dio.get<void>('me'), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);
    expect(
      server.requests.single.headers['Authorization'],
      'Bearer jeton-mort',
    );
    expect(await store.read(), isNull);
    expect(expired, 1);
  });

  test('une autre erreur ne touche pas à la session', () async {
    server.on('GET me', {'message': 'Erreur'}, status: 500);
    await expectLater(dio.get<void>('me'), throwsA(isA<DioException>()));
    expect((await store.read())?.token, 'jeton-mort');
  });

  test('session enregistrée sans jeton : un 401 la ferme aussi', () async {
    await store.write(
      const AccountModel(id: '1', phone: '0700000001', statusCode: 'active'),
    );
    server.on('GET me', {'message': 'Unauthenticated.'}, status: 401);
    var expired = 0;
    guard.expired.listen((_) => expired++);
    await expectLater(dio.get<void>('me'), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);
    expect(server.requests.single.headers['Authorization'], isNull);
    expect(await store.read(), isNull);
    expect(expired, 1);
  });

  test('hors session, un 401 (code de connexion) ne déclenche rien', () async {
    await store.write(null);
    server.on('POST auth/otp/verify', {'message': 'Code'}, status: 401);
    var expired = 0;
    guard.expired.listen((_) => expired++);
    await expectLater(
      dio.post<void>('auth/otp/verify'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expired, 0);
  });
}
