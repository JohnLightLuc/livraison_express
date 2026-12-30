import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/support/open_support_channel_use_case.dart';
import '../../../domain/usecases/support/read_support_contacts_use_case.dart';
import 'support_event.dart';
import 'support_state.dart';

/// BLoC du contact avec l'équipe Express (appel, WhatsApp, courriel).
@injectable
class SupportBloc extends Bloc<SupportEvent, SupportState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  SupportBloc(this._open, this._readContacts) : super(const SupportState()) {
    on<SupportStarted>(_onStarted, transformer: droppable());
    on<SupportChannelOpened>(_onOpened, transformer: droppable());
  }

  final OpenSupportChannelUseCase _open;
  final ReadSupportContactsUseCase _readContacts;

  /// Sans réseau, les boutons restent utilisables : ils relisent les coordonnées.
  Future<void> _onStarted(
    SupportStarted event,
    Emitter<SupportState> emit,
  ) async {
    if (await _readContacts(const NoParams()) case Success(:final value)) {
      emit(
        SupportState(
          contacts: value,
          failure: state.failure,
          failureTick: state.failureTick,
        ),
      );
    }
  }

  Future<void> _onOpened(
    SupportChannelOpened event,
    Emitter<SupportState> emit,
  ) async {
    final result = await _open(event.channel);
    if (result case ErrorResult(:final failure)) {
      emit(
        SupportState(
          contacts: state.contacts,
          failure: failure,
          failureTick: state.failureTick + 1,
        ),
      );
    }
  }
}
