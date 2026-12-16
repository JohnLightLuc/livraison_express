import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/auth/complete_profile_params.dart';
import '../../../domain/usecases/auth/complete_profile_use_case.dart';
import '../../../domain/usecases/auth/validate_profile_use_case.dart';
import 'signup_event.dart';
import 'signup_state.dart';
import 'signup_status.dart';

/// BLoC de l'inscription : prénom et nom du client à sa première connexion.
@injectable
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  SignupBloc(this._completeProfile, this._validateProfile)
    : super(const SignupState()) {
    on<SignupFirstNameChanged>(_onFirstName, transformer: sequential());
    on<SignupLastNameChanged>(_onLastName, transformer: sequential());
    on<SignupSubmitted>(_onSubmitted, transformer: droppable());
  }

  final CompleteProfileUseCase _completeProfile;
  final ValidateProfileUseCase _validateProfile;

  void _onFirstName(SignupFirstNameChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(firstName: event.value, errors: const {}));
  }

  void _onLastName(SignupLastNameChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(lastName: event.value, errors: const {}));
  }

  Future<void> _onSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    if (state.isBusy) return;
    final errors = _validateProfile(
      firstName: state.firstName,
      lastName: state.lastName,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    emit(state.copyWith(status: SignupStatus.saving));
    final result = await _completeProfile(
      CompleteProfileParams(
        firstName: state.firstName,
        lastName: state.lastName,
      ),
    );
    switch (result) {
      case Success():
        emit(state.copyWith(status: SignupStatus.saved));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: SignupStatus.failure, failure: failure));
    }
  }
}
