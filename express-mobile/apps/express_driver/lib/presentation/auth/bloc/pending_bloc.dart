import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/auth/simulate_approval_use_case.dart';
import 'pending_event.dart';
import 'pending_state.dart';
import 'pending_status.dart';

/// BLoC de la page « dossier en validation » (simulation de validation en dev).
///
/// Une fois validé, la session change et le routeur ouvre l'application.
@injectable
class PendingBloc extends Bloc<PendingEvent, PendingState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  PendingBloc(this._simulateApproval) : super(const PendingState()) {
    on<PendingApprovalSimulated>(_onSimulated, transformer: droppable());
  }

  final SimulateApprovalUseCase _simulateApproval;

  Future<void> _onSimulated(
    PendingApprovalSimulated event,
    Emitter<PendingState> emit,
  ) async {
    emit(const PendingState(status: PendingStatus.simulating));
    final result = await _simulateApproval(const NoParams());
    switch (result) {
      case Success():
        emit(const PendingState());
      case ErrorResult(:final failure):
        emit(PendingState(status: PendingStatus.failure, failure: failure));
    }
  }
}
