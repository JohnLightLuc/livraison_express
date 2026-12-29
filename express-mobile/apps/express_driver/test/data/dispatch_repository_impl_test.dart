import 'package:core/core.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/job/dispatch_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/too_far_exception.dart';
import 'package:express_driver/data/repositories/dispatch_repository_impl.dart';
import 'package:express_driver/domain/entities/job/driver_availability.dart';
import 'package:express_driver/domain/entities/job/job_progress.dart';
import 'package:express_driver/domain/entities/job/ongoing_job.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements DispatchRemoteDataSource {}

void main() {
  late MockRemote remote;

  setUp(() => remote = MockRemote());

  test('note du client envoyée', () async {
    when(
      () => remote.rateClient(jobId: '7', score: 3),
    ).thenAnswer((_) async {});
    final result = await DispatchRepositoryImpl(
      remote,
    ).rateClient(jobId: '7', score: 3);
    expect(result, isA<Success<void>>());
  });

  test('note du client hors réseau : NetworkFailure', () async {
    when(
      () => remote.rateClient(jobId: '7', score: 3),
    ).thenThrow(const NetworkException());
    final result = await DispatchRepositoryImpl(
      remote,
    ).rateClient(jobId: '7', score: 3);
    expect(result, const ErrorResult<void>(NetworkFailure()));
  });

  test('aucune course à reprendre : Success(null)', () async {
    when(() => remote.ongoing()).thenAnswer((_) async => null);
    expect(
      await DispatchRepositoryImpl(remote).ongoing(),
      const Success<OngoingJob?>(null),
    );
  });

  test('disponibilité hors réseau : NetworkFailure', () async {
    when(() => remote.availability()).thenThrow(const NetworkException());
    expect(
      await DispatchRepositoryImpl(remote).availability(),
      const ErrorResult<DriverAvailability>(NetworkFailure()),
    );
  });

  test(
    'trop loin de la destination : TooFarFailure avec les distances',
    () async {
      when(() => remote.advance('7', proof: any(named: 'proof'))).thenThrow(
        const TooFarException(distanceMeters: 9800, maximumMeters: 150),
      );
      expect(
        await DispatchRepositoryImpl(remote).advance('7'),
        const ErrorResult<JobProgress>(
          TooFarFailure(distanceMeters: 9800, maximumMeters: 150),
        ),
      );
    },
  );
}
