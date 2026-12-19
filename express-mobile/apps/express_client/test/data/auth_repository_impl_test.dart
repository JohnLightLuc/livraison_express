import 'package:core/core.dart';
import 'package:express_client/data/datasources/auth/auth_remote_data_source.dart';
import 'package:express_client/data/datasources/auth/invalid_code_exception.dart';
import 'package:express_client/data/datasources/auth/network_exception.dart';
import 'package:express_client/data/datasources/auth/rate_limited_exception.dart';
import 'package:express_client/data/local/memory_session_store.dart';
import 'package:express_client/data/models/auth/account_model.dart';
import 'package:express_client/data/models/auth/otp_challenge_model.dart';
import 'package:express_client/data/repositories/auth_repository_impl.dart';
import 'package:express_client/domain/entities/auth/otp_challenge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockRemote remote;
  late AuthRepositoryImpl repository;

  const model = AccountModel(
    id: 'client-1',
    phone: '0708091011',
    statusCode: 'active',
    firstName: 'Awa',
    lastName: 'Diabaté',
  );

  setUp(() {
    remote = MockRemote();
    when(() => remote.revokeSession()).thenAnswer((_) async {});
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
}
