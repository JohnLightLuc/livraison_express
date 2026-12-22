import 'package:core/core.dart';
import 'package:express_driver/domain/entities/job/driver_availability.dart';
import 'package:express_driver/domain/repositories/dispatch_repository.dart';
import 'package:express_driver/domain/usecases/job/read_availability_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDispatchRepository extends Mock implements DispatchRepository {}

void main() {
  test('lit la disponibilité auprès du repository', () async {
    final repository = MockDispatchRepository();
    const value = DriverAvailability(online: true, hasInsulatedBag: false);
    when(repository.availability).thenAnswer((_) async => const Success(value));
    expect(
      await ReadAvailabilityUseCase(repository)(const NoParams()),
      const Success(value),
    );
  });
}
