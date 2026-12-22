import 'package:core/core.dart';
import 'package:express_driver/domain/entities/job/ongoing_job.dart';
import 'package:express_driver/domain/repositories/dispatch_repository.dart';
import 'package:express_driver/domain/usecases/job/resume_job_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDispatchRepository extends Mock implements DispatchRepository {}

void main() {
  test('demande la course ouverte au repository', () async {
    final repository = MockDispatchRepository();
    when(
      repository.ongoing,
    ).thenAnswer((_) async => const Success<OngoingJob?>(null));
    expect(
      await ResumeJobUseCase(repository)(const NoParams()),
      const Success<OngoingJob?>(null),
    );
    verify(repository.ongoing).called(1);
  });
}
