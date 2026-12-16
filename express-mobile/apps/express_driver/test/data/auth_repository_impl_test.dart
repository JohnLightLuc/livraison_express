import 'package:core/core.dart';
import 'package:express_driver/data/datasources/auth/auth_remote_data_source.dart';
import 'package:express_driver/data/datasources/auth/invalid_code_exception.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/auth/rate_limited_exception.dart';
import 'package:express_driver/data/local/memory_session_store.dart';
import 'package:express_driver/data/models/auth/account_model.dart';
import 'package:express_driver/data/models/auth/otp_challenge_model.dart';
import 'package:express_driver/data/repositories/auth_repository_impl.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/driver_application.dart';
import 'package:express_driver/domain/entities/auth/driver_zone.dart';
import 'package:express_driver/domain/entities/auth/otp_challenge.dart';
import 'package:express_driver/domain/entities/auth/vehicle_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockRemote remote;
  late AuthRepositoryImpl repository;

  const model = AccountModel(
    id: 'driver-1',
    phone: '0708091011',
    statusCode: 'active',
    firstName: 'Awa',
    lastName: 'Diabaté',
    zoneCode: 'cocody',
    vehicleCode: 'moto',
  );

  setUp(() {
    remote = MockRemote();
    repository = AuthRepositoryImpl(remote, MemorySessionStore());
  });

  test('requestOtp convertit le modèle en entité', () async {
    when(() => remote.requestOtp('0708091011')).thenAnswer(
      (_) async =>
          const OtpChallengeModel(phone: '0708091011', resendAfter: 30),
    );
    final result = await repository.requestOtp('0708091011');
    expect(result, isA<Success<dynamic>>());
    expect((result as Success<OtpChallenge>).value.resendAfterSeconds, 30);
  });

  test('requestOtp : trop de demandes devient RateLimitedFailure', () async {
    when(
      () => remote.requestOtp(any()),
    ).thenThrow(const RateLimitedException());
    final result = await repository.requestOtp('0708091013');
    expect(result, const ErrorResult<dynamic>(RateLimitedFailure()));
  });

  test('verifyOtp : mauvais code devient InvalidCodeFailure', () async {
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenThrow(const InvalidCodeException());
    final result = await repository.verifyOtp(
      phone: '0708091011',
      code: '0000',
    );
    expect(result, const ErrorResult<dynamic>(InvalidCodeFailure()));
  });

  test(
    'erreur réseau devient NetworkFailure, erreur inconnue UnknownFailure',
    () async {
      when(() => remote.requestOtp(any())).thenThrow(const NetworkException());
      expect(
        await repository.requestOtp('x'),
        const ErrorResult<dynamic>(NetworkFailure()),
      );
      when(() => remote.requestOtp(any())).thenThrow(StateError('boom'));
      expect(
        await repository.requestOtp('x'),
        const ErrorResult<dynamic>(UnknownFailure()),
      );
    },
  );

  test('verifyOtp ouvre la session et la diffuse', () async {
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => model);
    final emissions = <String?>[];
    final sub = repository.watchSession().listen(
      (a) => emissions.add(a?.firstName),
    );
    await Future<void>.delayed(Duration.zero);
    await repository.verifyOtp(phone: '0708091011', code: '1234');
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(emissions, [null, 'Awa']);
  });

  test('signOut ferme la session', () async {
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => model);
    await repository.verifyOtp(phone: '0708091011', code: '1234');
    await repository.signOut();
    final restored = await repository.restoreSession();
    expect((restored as Success<dynamic>).value, isNull);
  });

  test(
    'submitApplication envoie le dossier et le compte passe en validation',
    () async {
      when(
        () => remote.verifyOtp(
          phone: any(named: 'phone'),
          code: any(named: 'code'),
        ),
      ).thenAnswer(
        (_) async => const AccountModel(
          id: 'driver-1',
          phone: '0708091011',
          statusCode: 'pending',
        ),
      );
      when(
        () => remote.submitApplication(
          accountId: any(named: 'accountId'),
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          zoneCode: any(named: 'zoneCode'),
          vehicleCode: any(named: 'vehicleCode'),
          documentCodes: any(named: 'documentCodes'),
        ),
      ).thenAnswer((_) async => model.copyWith(statusCode: 'pending'));
      await repository.verifyOtp(phone: '0708091011', code: '1234');
      final result = await repository.submitApplication(
        DriverApplication(
          firstName: 'Awa',
          lastName: 'Diabaté',
          zone: DriverZone.cocody,
          vehicle: VehicleKind.moto,
          documents: {
            for (final d in DocumentKind.values) d: '/tmp/${d.code}.jpg',
          },
        ),
      );
      final account = (result as Success<Account>).value;
      expect(account.status, AccountStatus.pending);
      expect(account.vehicle, VehicleKind.moto);
    },
  );

  test('submitApplication sans session : NetworkFailure', () async {
    final result = await repository.submitApplication(
      const DriverApplication(
        firstName: 'A',
        lastName: 'B',
        zone: DriverZone.cocody,
        vehicle: VehicleKind.moto,
        documents: {},
      ),
    );
    expect(result, const ErrorResult<dynamic>(NetworkFailure()));
  });
}
