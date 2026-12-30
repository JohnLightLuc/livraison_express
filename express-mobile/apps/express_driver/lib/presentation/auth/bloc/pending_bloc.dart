import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/auth/refresh_account_use_case.dart';
import 'pending_event.dart';
import 'pending_state.dart';
import 'pending_status.dart';

/// BLoC de la page « dossier en validation » : relit le dossier sur le serveur.
///
/// Un dossier validé met la session à jour : le routeur ouvre alors l'application.
@injectable
class PendingBloc extends Bloc<PendingEvent, PendingState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  PendingBloc(this._refresh, {@ignoreParam this.every = defaultEvery})
    : super(const PendingState()) {
    on<PendingStarted>(_onStarted, transformer: restartable());
    on<PendingRefreshRequested>(_onRefresh, transformer: droppable());
  }

  /// Délai par défaut entre deux relectures automatiques.
  static const Duration defaultEvery = Duration(seconds: 30);

  /// Délai entre deux relectures automatiques.
  final Duration every;

  final RefreshAccountUseCase _refresh;

  /// Relecture silencieuse tant que la page est ouverte.
  Future<void> _onStarted(
    PendingStarted event,
    Emitter<PendingState> emit,
  ) async {
    while (!emit.isDone) {
      await Future<void>.delayed(every);
      if (emit.isDone || isClosed) return;
      await _refresh(const NoParams());
    }
  }

  Future<void> _onRefresh(
    PendingRefreshRequested event,
    Emitter<PendingState> emit,
  ) async {
    emit(const PendingState(status: PendingStatus.checking));
    final result = await _refresh(const NoParams());
    switch (result) {
      case Success():
        emit(const PendingState());
      case ErrorResult(:final failure):
        emit(PendingState(status: PendingStatus.failure, failure: failure));
    }
  }
}
