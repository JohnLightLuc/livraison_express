import 'package:core/core.dart';
import 'package:express_driver/domain/repositories/dispatch_repository.dart';
import 'package:express_driver/domain/usecases/job/rate_client_params.dart';
import 'package:express_driver/domain/usecases/job/rate_client_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDispatchRepository extends Mock implements DispatchRepository {}

void main() {
  test('transmet la note du client au repository', () async {
    final repository = MockDispatchRepository();
    when(
      () => repository.rateClient(jobId: 'job-1', score: 5),
    ).thenAnswer((_) async => const Success(null));
    final result = await RateClientUseCase(repository)(
      const RateClientParams(jobId: 'job-1', score: 5),
    );
    expect(result, isA<Success<void>>());
    verify(() => repository.rateClient(jobId: 'job-1', score: 5)).called(1);
  });
}
