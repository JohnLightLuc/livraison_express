import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/history/history_status.dart';
import 'package:express_client/domain/entities/history/past_ride.dart';
import 'package:express_client/domain/entities/history/ride_history_page.dart';
import 'package:express_client/domain/usecases/history/load_history_params.dart';
import 'package:express_client/domain/usecases/history/load_history_use_case.dart';
import 'package:express_client/presentation/history/bloc/history_bloc.dart';
import 'package:express_client/presentation/history/bloc/history_event.dart';
import 'package:express_client/presentation/history/bloc/history_state.dart';
import 'package:express_client/presentation/history/bloc/history_status_phase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLoad extends Mock implements LoadHistoryUseCase {}

PastRide ride(String id) => PastRide(
  id: id,
  status: HistoryStatus.delivered,
  pickupName: 'Plateau',
  dropoffName: 'Angré',
  price: 1500,
  createdAt: DateTime(2026, 12, 19),
);

void main() {
  late MockLoad load;

  setUpAll(() => registerFallbackValue(const LoadHistoryParams(1)));
  setUp(() => load = MockLoad());

  blocTest<HistoryBloc, HistoryState>(
    'première page puis page suivante, sans doublon',
    build: () {
      when(() => load(const LoadHistoryParams(1))).thenAnswer(
        (_) async => Success(
          RideHistoryPage(
            rides: [ride('3'), ride('2')],
            page: 1,
            hasMore: true,
          ),
        ),
      );
      when(() => load(const LoadHistoryParams(2))).thenAnswer(
        (_) async => Success(
          RideHistoryPage(
            rides: [ride('2'), ride('1')],
            page: 2,
            hasMore: false,
          ),
        ),
      );
      return HistoryBloc(load);
    },
    act: (b) async {
      b.add(const HistoryStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const HistoryNextPageRequested());
      await Future<void>.delayed(Duration.zero);
      // Plus de page : aucun nouvel appel.
      b.add(const HistoryNextPageRequested());
    },
    verify: (b) {
      expect(b.state.rides.map((r) => r.id), ['3', '2', '1']);
      expect(b.state.hasMore, isFalse);
      verify(() => load(const LoadHistoryParams(2))).called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'échec du premier chargement : phase failure',
    build: () {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return HistoryBloc(load);
    },
    act: (b) => b.add(const HistoryStarted()),
    expect: () => [
      const HistoryState(),
      const HistoryState(
        phase: HistoryPhase.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<HistoryBloc, HistoryState>(
    'échec d’un rafraîchissement : la liste reste affichée',
    build: () => HistoryBloc(load),
    seed: () =>
        HistoryState(phase: HistoryPhase.ready, rides: [ride('1')], page: 1),
    setUp: () => when(
      () => load(any()),
    ).thenAnswer((_) async => const ErrorResult(NetworkFailure())),
    act: (b) => b.add(const HistoryRefreshed()),
    verify: (b) {
      expect(b.state.phase, HistoryPhase.ready);
      expect(b.state.rides, hasLength(1));
      expect(b.state.failure, const NetworkFailure());
    },
  );
}
