import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/history/active_rides.dart';
import '../../../domain/usecases/history/watch_active_rides_use_case.dart';
import 'active_rides_event.dart';
import 'active_rides_state.dart';

/// BLoC des courses en cours (carte de l'accueil, blocage d'une nouvelle commande).
@injectable
class ActiveRidesBloc extends Bloc<ActiveRidesEvent, ActiveRidesState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  ActiveRidesBloc(this._watch) : super(const ActiveRidesState()) {
    on<ActiveRidesStarted>(_onStarted, transformer: restartable());
  }

  final WatchActiveRidesUseCase _watch;

  static const Duration _retry = Duration(seconds: 10);

  /// Une coupure garde le dernier état connu, puis l'écoute reprend.
  Future<void> _onStarted(
    ActiveRidesStarted event,
    Emitter<ActiveRidesState> emit,
  ) async {
    while (!emit.isDone) {
      await emit.forEach<Result<ActiveRides>>(
        _watch(),
        onData: (result) => switch (result) {
          Success(:final value) => ActiveRidesState(
            rides: value.rides,
            canOrder: value.canOrder,
          ),
          ErrorResult() => state,
        },
      );
      if (emit.isDone) return;
      await Future<void>.delayed(_retry);
    }
  }
}
