import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/support/open_support_channel_use_case.dart';
import 'support_event.dart';
import 'support_state.dart';

/// BLoC du contact avec l'équipe Express (appel, WhatsApp, courriel).
@injectable
class SupportBloc extends Bloc<SupportEvent, SupportState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  SupportBloc(this._open) : super(const SupportState()) {
    on<SupportChannelOpened>(_onOpened, transformer: droppable());
  }

  final OpenSupportChannelUseCase _open;

  Future<void> _onOpened(
    SupportChannelOpened event,
    Emitter<SupportState> emit,
  ) async {
    final result = await _open(event.channel);
    if (result case ErrorResult(:final failure)) {
      emit(SupportState(failure: failure, failureTick: state.failureTick + 1));
    }
  }
}
