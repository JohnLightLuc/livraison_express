import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/history/active_rides.dart';
import 'package:express_client/domain/entities/history/history_status.dart';
import 'package:express_client/domain/entities/history/past_ride.dart';
import 'package:express_client/domain/usecases/history/watch_active_rides_use_case.dart';
import 'package:express_client/presentation/home/bloc/active_rides_bloc.dart';
import 'package:express_client/presentation/home/bloc/active_rides_event.dart';
import 'package:express_client/presentation/home/bloc/active_rides_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatch extends Mock implements WatchActiveRidesUseCase {}

final ride = PastRide(
  id: '1',
  status: HistoryStatus.ongoing,
  pickupName: 'Plateau',
  dropoffName: 'Angré',
  price: 1700,
  createdAt: DateTime(2026, 12, 19),
);

void main() {
  late MockWatch watch;
  late StreamController<Result<ActiveRides>> updates;

  setUp(() {
    watch = MockWatch();
    updates = StreamController();
    when(() => watch()).thenAnswer((_) => updates.stream);
  });
  tearDown(() => unawaited(updates.close()));

  blocTest<ActiveRidesBloc, ActiveRidesState>(
    'course en cours puis terminée ; une coupure garde le dernier état',
    build: () => ActiveRidesBloc(watch),
    act: (b) async {
      b.add(const ActiveRidesStarted());
      await Future<void>.delayed(Duration.zero);
      updates
        ..add(Success(ActiveRides(rides: [ride], canOrder: false)))
        ..add(const ErrorResult(NetworkFailure()))
        ..add(const Success(ActiveRides(rides: [], canOrder: true)));
    },
    expect: () => [
      ActiveRidesState(rides: [ride], canOrder: false),
      const ActiveRidesState(),
    ],
  );
}
