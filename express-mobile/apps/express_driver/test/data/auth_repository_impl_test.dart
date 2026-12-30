import 'dart:async';

import 'package:core/core.dart';
import 'package:express_driver/data/datasources/auth/auth_remote_data_source.dart';
import 'package:express_driver/data/datasources/auth/invalid_code_exception.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/auth/rate_limited_exception.dart';
import 'package:express_driver/data/datasources/auth/session_expired_exception.dart';
import 'package:express_driver/data/datasources/live/live_updates_data_source.dart';
import 'package:express_driver/data/datasources/live/polling_live_updates_data_source.dart';
import 'package:express_driver/data/local/memory_session_store.dart';
import 'package:express_driver/data/local/session_guard.dart';
import 'package:express_driver/data/models/auth/account_model.dart';
import 'package:express_driver/data/models/auth/driver_document_model.dart';
import 'package:express_driver/data/models/auth/otp_challenge_model.dart';
import 'package:express_driver/data/repositories/auth_repository_impl.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/document_replacement.dart';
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
    when(() => remote.revokeSession()).thenAnswer((_) async {});
    repository = AuthRepositoryImpl(
      remote,
      MemorySessionStore(),
      SessionGuard(),
      const PollingLiveUpdatesDataSource(),
    );
  });

  test('replaceDocument : date au format de l\'API, session à jour', () async {
    const rejected = AccountModel(
      id: 'driver-1',
      phone: '0708091011',
      statusCode: 'pending',
      firstName: 'Awa',
      lastName: 'Diabaté',
      token: 't|1',
      documents: [
        DriverDocumentModel(
          typeCode: 'license',
          statusCode: 'rejected',
          rejectionReason: 'Photo floue',
        ),
        DriverDocumentModel(typeCode: 'inconnu', statusCode: 'rejected'),
      ],
    );
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => rejected);
    when(
      () => remote.replaceDocument(
        documentCode: 'license',
        photoPath: '/tmp/a.jpg',
        expiryDate: '2030-05-09',
      ),
    ).thenAnswer(
      (_) async => rejected.copyWith(
        documents: const [
          DriverDocumentModel(typeCode: 'license', statusCode: 'pending'),
        ],
      ),
    );
    final opened = await repository.verifyOtp(phone: '0708091011', code: '1');
    final before = (opened as Success<Account>).value.rejectedDocuments;
    expect(before.single.kind, DocumentKind.license);
    expect(before.single.rejectionReason, 'Photo floue');

    await repository.replaceDocument(
      DocumentReplacement(
        kind: DocumentKind.license,
        photoPath: '/tmp/a.jpg',
        expiry: DateTime(2030, 5, 9),
      ),
    );
    final session = await repository.watchSession().first;
    expect(session!.rejectedDocuments, isEmpty);
  });

  test('les documents survivent au stockage local', () {
    const document = DriverDocumentModel(
      typeCode: 'license',
      statusCode: 'rejected',
      rejectionReason: 'Photo floue',
    );
    const account = AccountModel(
      id: '1',
      phone: '',
      statusCode: 'pending',
      documents: [document],
    );
    final json = account.withToken('t').toJson();
    final read = AccountModel.fromJson(json).documents.single;
    expect(read.toJson(), document.toJson());
    expect(AccountModel.fromJson(json..remove('documents')).documents, isEmpty);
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
          documentPaths: any(named: 'documentPaths'),
          expiryDates: any(named: 'expiryDates'),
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
          expiries: {
            DocumentKind.license: DateTime(2030, 5, 9),
            DocumentKind.insurance: DateTime(2027, 1, 20),
          },
        ),
      );
      final account = (result as Success<Account>).value;
      final sent = verify(
        () => remote.submitApplication(
          accountId: any(named: 'accountId'),
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          zoneCode: any(named: 'zoneCode'),
          vehicleCode: any(named: 'vehicleCode'),
          documentPaths: captureAny(named: 'documentPaths'),
          expiryDates: captureAny(named: 'expiryDates'),
        ),
      ).captured;
      expect((sent[0] as Map<String, String>)['license'], '/tmp/license.jpg');
      expect(sent[1], {'license': '2030-05-09', 'insurance': '2027-01-20'});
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

  group('restoreSession', () {
    const stored = AccountModel(
      id: 'd',
      phone: '0708091011',
      statusCode: 'active',
      token: 'tok',
    );

    test('met à jour le compte depuis le serveur et garde le jeton', () async {
      final store = MemorySessionStore();
      await store.write(stored);
      repository = AuthRepositoryImpl(
        remote,
        store,
        SessionGuard(),
        const PollingLiveUpdatesDataSource(),
      );
      when(() => remote.fetchAccount()).thenAnswer(
        (_) async => const AccountModel(
          id: 'x',
          phone: '0708091011',
          statusCode: 'blocked',
          blockReason: 'Fraude',
        ),
      );
      final result = await repository.restoreSession();
      expect(
        (result as Success<Account?>).value!.status,
        AccountStatus.blocked,
      );
      expect((await store.read())!.token, 'tok');
    });

    test('jeton refusé : session fermée', () async {
      final store = MemorySessionStore();
      await store.write(stored);
      repository = AuthRepositoryImpl(
        remote,
        store,
        SessionGuard(),
        const PollingLiveUpdatesDataSource(),
      );
      when(
        () => remote.fetchAccount(),
      ).thenThrow(const SessionExpiredException());
      final result = await repository.restoreSession();
      expect((result as Success<Account?>).value, isNull);
      expect(await store.read(), isNull);
    });

    test('hors ligne : on garde la session enregistrée', () async {
      final store = MemorySessionStore();
      await store.write(stored);
      repository = AuthRepositoryImpl(
        remote,
        store,
        SessionGuard(),
        const PollingLiveUpdatesDataSource(),
      );
      when(() => remote.fetchAccount()).thenThrow(const NetworkException());
      final result = await repository.restoreSession();
      expect((result as Success<Account?>).value!.id, stored.id);
    });
  });

  test('un jeton refusé par le serveur ferme la session publiée', () async {
    final guard = SessionGuard();
    final store = MemorySessionStore();
    final repo = AuthRepositoryImpl(
      remote,
      store,
      guard,
      const PollingLiveUpdatesDataSource(),
    );
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => model);
    await repo.verifyOtp(phone: '0700000001', code: '1234');
    final next = repo.watchSession().skip(1).first;
    // Laisse le flux s'abonner avant le signal.
    await Future<void>.delayed(Duration.zero);
    guard.expire();
    expect(await next, isNull);
  });

  test('un signal « compte modifié » relit le compte et le publie', () async {
    final live = FakeLive();
    final repo = AuthRepositoryImpl(
      remote,
      MemorySessionStore(),
      SessionGuard(),
      live,
    );
    when(
      () => remote.verifyOtp(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => model.withToken('jeton'));
    when(
      () => remote.fetchAccount(),
    ).thenAnswer((_) async => model.copyWith(statusCode: 'blocked'));
    await repo.verifyOtp(phone: '0700000002', code: '1234');
    final next = repo.watchSession().skip(1).first;
    await Future<void>.delayed(Duration.zero);
    live.emit('account.updated');
    expect((await next)?.status, AccountStatus.blocked);
  });
}

class FakeLive implements LiveUpdatesDataSource {
  final StreamController<String> _signals = StreamController.broadcast();

  /// Émet un signal du serveur.
  void emit(String name) => _signals.add(name);

  @override
  Stream<String> get signals => _signals.stream;

  @override
  bool get isLive => false;

  @override
  Future<void> wait(Duration max) => Future<void>.delayed(max);
}
