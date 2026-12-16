import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/settings/read_app_version_use_case.dart';
import 'app_info_event.dart';
import 'app_info_state.dart';

/// BLoC de l'écran « À propos » : version de l'application.
@injectable
class AppInfoBloc extends Bloc<AppInfoEvent, AppInfoState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  AppInfoBloc(this._readVersion) : super(const AppInfoState()) {
    on<AppInfoStarted>(_onStarted, transformer: droppable());
  }

  final ReadAppVersionUseCase _readVersion;

  Future<void> _onStarted(
    AppInfoStarted event,
    Emitter<AppInfoState> emit,
  ) async {
    final result = await _readVersion(const NoParams());
    if (result case Success(:final value)) {
      emit(AppInfoState(version: value));
    }
  }
}
