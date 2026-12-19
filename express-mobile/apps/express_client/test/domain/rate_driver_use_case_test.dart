import 'package:core/core.dart';
import 'package:express_client/domain/repositories/ride_repository.dart';
import 'package:express_client/domain/usecases/ride/rate_driver_params.dart';
import 'package:express_client/domain/usecases/ride/rate_driver_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRideRepository extends Mock implements RideRepository {}

void main() {
  test('transmet la note du livreur au repository', () async {
    final repository = MockRideRepository();
    when(
      () => repository.rateDriver(orderId: 'order-1', score: 3),
    ).thenAnswer((_) async => const Success(null));
    final result = await RateDriverUseCase(repository)(
      const RateDriverParams(orderId: 'order-1', score: 3),
    );
    expect(result, isA<Success<void>>());
    verify(() => repository.rateDriver(orderId: 'order-1', score: 3)).called(1);
  });
}
