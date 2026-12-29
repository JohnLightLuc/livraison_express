import 'dart:async';

import 'package:core/core.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/push/device_remote_data_source.dart';
import 'package:express_driver/data/datasources/push/push_data_source.dart';
import 'package:express_driver/data/repositories/push_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPush extends Mock implements PushDataSource {}

class MockDevices extends Mock implements DeviceRemoteDataSource {}

void main() {
  late MockPush push;
  late MockDevices devices;
  late StreamController<String> refreshes;

  setUp(() {
    push = MockPush();
    devices = MockDevices();
    refreshes = StreamController<String>.broadcast();
    when(() => push.platform).thenReturn('android');
    when(() => push.tokenRefreshes).thenAnswer((_) => refreshes.stream);
    when(() => push.stop()).thenAnswer((_) async {});
    when(
      () => devices.register(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenAnswer((_) async {});
    when(() => devices.unregister(any())).thenAnswer((_) async {});
  });
  tearDown(() => unawaited(refreshes.close()));

  test('enregistre le jeton, puis chaque nouveau jeton', () async {
    when(() => push.start()).thenAnswer((_) async => 'tok-1');
    final repository = PushRepositoryImpl(push, devices);

    expect(await repository.enable(), const Success<void>(null));
    refreshes.add('tok-2');
    await Future<void>.delayed(Duration.zero);

    verify(
      () => devices.register(token: 'tok-1', platform: 'android'),
    ).called(1);
    verify(
      () => devices.register(token: 'tok-2', platform: 'android'),
    ).called(1);
  });

  test(
    'refus de l\'utilisateur : rien n\'est envoyé, ce n\'est pas un échec',
    () async {
      when(() => push.start()).thenAnswer((_) async => null);
      final repository = PushRepositoryImpl(push, devices);

      expect(await repository.enable(), const Success<void>(null));
      verifyNever(
        () => devices.register(
          token: any(named: 'token'),
          platform: any(named: 'platform'),
        ),
      );
    },
  );

  test('pas de réseau : NetworkFailure', () async {
    when(() => push.start()).thenAnswer((_) async => 'tok-1');
    when(
      () => devices.register(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenThrow(const NetworkException());

    expect(
      await PushRepositoryImpl(push, devices).enable(),
      const ErrorResult<void>(NetworkFailure()),
    );
  });

  test('désactiver retire le jeton du serveur puis l\'oublie', () async {
    when(() => push.start()).thenAnswer((_) async => 'tok-1');
    final repository = PushRepositoryImpl(push, devices);
    await repository.enable();

    expect(await repository.disable(), const Success<void>(null));
    verify(() => devices.unregister('tok-1')).called(1);
    verify(() => push.stop()).called(1);
  });
}
