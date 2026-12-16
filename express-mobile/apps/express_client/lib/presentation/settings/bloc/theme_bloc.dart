import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/settings/theme_preference.dart';
import '../../../domain/usecases/settings/read_theme_preference_use_case.dart';
import '../../../domain/usecases/settings/save_theme_preference_use_case.dart';
import 'theme_event.dart';
import 'theme_state.dart';

/// BLoC de l'apparence (automatique, clair, sombre), conservée entre les lancements.
@singleton
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  ThemeBloc(this._read, this._save) : super(const ThemeState()) {
    on<ThemeStarted>(_onStarted, transformer: droppable());
    on<ThemePreferenceSelected>(_onSelected, transformer: sequential());
  }

  final ReadThemePreferenceUseCase _read;
  final SaveThemePreferenceUseCase _save;

  Future<void> _onStarted(ThemeStarted event, Emitter<ThemeState> emit) async {
    final result = await _read(const NoParams());
    final preference = switch (result) {
      Success(:final value) => value,
      ErrorResult() => ThemePreference.system,
    };
    emit(ThemeState(preference: preference, loaded: true));
  }

  Future<void> _onSelected(
    ThemePreferenceSelected event,
    Emitter<ThemeState> emit,
  ) async {
    emit(ThemeState(preference: event.preference, loaded: true));
    await _save(event.preference);
  }
}
