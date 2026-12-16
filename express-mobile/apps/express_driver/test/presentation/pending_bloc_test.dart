import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/usecases/auth/simulate_approval_use_case.dart';
import 'package:express_driver/presentation/auth/bloc/pending_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/pending_event.dart';
import 'package:express_driver/presentation/auth/bloc/pending_state.dart';
import 'package:express_driver/presentation/auth/bloc/pending_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSimulate extends Mock implements SimulateApprovalUseCase {}

void main() {
  late MockSimulate simulate;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => simulate = MockSimulate());

  blocTest<PendingBloc, PendingState>(
    'validation simulée : passe par simulating puis revient à waiting',
    build: () {
      when(() => simulate(any())).thenAnswer(
        (_) async => const Success(
          Account(id: 'a', phone: '0708091077', status: AccountStatus.active),
        ),
      );
      return PendingBloc(simulate);
    },
    act: (b) => b.add(const PendingApprovalSimulated()),
    expect: () => [
      const PendingState(status: PendingStatus.simulating),
      const PendingState(),
    ],
  );

  blocTest<PendingBloc, PendingState>(
    'échec : status failure avec la Failure',
    build: () {
      when(
        () => simulate(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return PendingBloc(simulate);
    },
    act: (b) => b.add(const PendingApprovalSimulated()),
    expect: () => [
      const PendingState(status: PendingStatus.simulating),
      const PendingState(
        status: PendingStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );
}
