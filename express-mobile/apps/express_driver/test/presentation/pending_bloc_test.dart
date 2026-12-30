import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/usecases/auth/refresh_account_use_case.dart';
import 'package:express_driver/presentation/auth/bloc/pending_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/pending_event.dart';
import 'package:express_driver/presentation/auth/bloc/pending_state.dart';
import 'package:express_driver/presentation/auth/bloc/pending_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRefresh extends Mock implements RefreshAccountUseCase {}

const account = Account(
  id: 'd1',
  phone: '0700000002',
  status: AccountStatus.pending,
);

void main() {
  late MockRefresh refresh;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => refresh = MockRefresh());

  blocTest<PendingBloc, PendingState>(
    'vérification à la demande : checking puis retour à waiting',
    build: () {
      when(
        () => refresh(any()),
      ).thenAnswer((_) async => const Success(account));
      return PendingBloc(refresh);
    },
    act: (b) => b.add(const PendingRefreshRequested()),
    expect: () => [
      const PendingState(status: PendingStatus.checking),
      const PendingState(),
    ],
  );

  blocTest<PendingBloc, PendingState>(
    'vérification impossible : failure',
    build: () {
      when(
        () => refresh(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return PendingBloc(refresh);
    },
    act: (b) => b.add(const PendingRefreshRequested()),
    expect: () => [
      const PendingState(status: PendingStatus.checking),
      const PendingState(
        status: PendingStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<PendingBloc, PendingState>(
    'page ouverte : le dossier est relu régulièrement, sans rien afficher',
    build: () {
      when(
        () => refresh(any()),
      ).thenAnswer((_) async => const Success(account));
      return PendingBloc(refresh, every: const Duration(milliseconds: 10));
    },
    act: (b) => b.add(const PendingStarted()),
    wait: const Duration(milliseconds: 45),
    expect: () => <PendingState>[],
    verify: (_) => verify(() => refresh(any())).called(greaterThanOrEqualTo(2)),
  );
}
