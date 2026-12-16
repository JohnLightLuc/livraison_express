import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/settings/complete_onboarding_use_case.dart';
import '../../../domain/usecases/settings/read_onboarding_seen_use_case.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

/// BLoC de l'introduction : affichée au premier lancement seulement.
@singleton
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  OnboardingBloc(this._read, this._complete) : super(const OnboardingState()) {
    on<OnboardingStarted>(_onStarted, transformer: droppable());
    on<OnboardingCompleted>(_onCompleted, transformer: droppable());
  }

  final ReadOnboardingSeenUseCase _read;
  final CompleteOnboardingUseCase _complete;

  Future<void> _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    final result = await _read(const NoParams());
    emit(
      OnboardingState(
        seen: result is Success<bool> && result.value,
        loaded: true,
      ),
    );
  }

  Future<void> _onCompleted(
    OnboardingCompleted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingState(seen: true, loaded: true));
    await _complete(const NoParams());
  }
}
