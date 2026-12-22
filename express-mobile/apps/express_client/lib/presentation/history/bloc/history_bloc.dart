import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/history/load_history_params.dart';
import '../../../domain/usecases/history/load_history_use_case.dart';
import 'history_event.dart';
import 'history_state.dart';
import 'history_status_phase.dart';

/// BLoC de l'historique des courses, page par page.
@injectable
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  HistoryBloc(this._load) : super(const HistoryState()) {
    on<HistoryStarted>(_onFirstPage, transformer: restartable());
    on<HistoryRefreshed>(_onFirstPage, transformer: restartable());
    on<HistoryNextPageRequested>(_onNextPage, transformer: droppable());
  }

  final LoadHistoryUseCase _load;

  Future<void> _onFirstPage(
    HistoryEvent event,
    Emitter<HistoryState> emit,
  ) async {
    final refreshing = state.rides.isNotEmpty;
    emit(
      refreshing
          ? state.copyWith(isRefreshing: true)
          : state.copyWith(phase: HistoryPhase.loading),
    );
    final result = await _load(const LoadHistoryParams(1));
    switch (result) {
      case Success(:final value):
        emit(
          HistoryState(
            phase: HistoryPhase.ready,
            rides: value.rides,
            page: value.page,
            hasMore: value.hasMore,
          ),
        );
      case ErrorResult(:final failure):
        // Les courses déjà affichées restent visibles.
        emit(
          state.copyWith(
            phase: refreshing ? HistoryPhase.ready : HistoryPhase.failure,
            isRefreshing: false,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _onNextPage(
    HistoryNextPageRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (state.phase != HistoryPhase.ready ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    final result = await _load(LoadHistoryParams(state.page + 1));
    switch (result) {
      case Success(:final value):
        // Une course créée entre deux pages décale la liste : pas de doublon.
        final known = {for (final r in state.rides) r.id};
        emit(
          state.copyWith(
            rides: [
              ...state.rides,
              ...value.rides.where((r) => !known.contains(r.id)),
            ],
            page: value.page,
            hasMore: value.hasMore,
            isLoadingMore: false,
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(isLoadingMore: false, failure: failure));
    }
  }
}
