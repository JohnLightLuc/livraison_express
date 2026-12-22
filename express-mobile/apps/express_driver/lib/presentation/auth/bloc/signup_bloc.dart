import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/document_kind.dart';
import '../../../domain/entities/auth/driver_application.dart';
import '../../../domain/entities/auth/photo_source.dart';
import '../../../domain/usecases/auth/pick_document_photo_use_case.dart';
import '../../../domain/usecases/auth/pick_photo_params.dart';
import '../../../domain/usecases/auth/submit_application_use_case.dart';
import '../../../domain/usecases/auth/validate_application_use_case.dart';
import 'signup_event.dart';
import 'signup_state.dart';
import 'signup_status.dart';
import 'signup_step.dart';

/// BLoC de l'inscription du livreur : identité, véhicule puis documents.
@injectable
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  SignupBloc(this._submit, this._validate, this._pickPhoto)
    : super(const SignupState()) {
    on<SignupFirstNameChanged>(
      (e, emit) => emit(state.copyWith(firstName: e.value, errors: const {})),
      transformer: sequential(),
    );
    on<SignupLastNameChanged>(
      (e, emit) => emit(state.copyWith(lastName: e.value, errors: const {})),
      transformer: sequential(),
    );
    on<SignupZoneSelected>(
      (e, emit) => emit(state.copyWith(zone: e.value)),
      transformer: sequential(),
    );
    on<SignupVehicleSelected>(
      (e, emit) => emit(state.copyWith(vehicle: e.value)),
      transformer: sequential(),
    );
    on<SignupDocumentRequested>(
      _onDocumentRequested,
      transformer: sequential(),
    );
    on<SignupDocumentRemoved>(_onDocumentRemoved, transformer: sequential());
    on<SignupDocumentExpirySet>(
      (e, emit) => emit(
        state.copyWith(
          expiries: {...state.expiries, e.kind: e.date},
          errors: const {},
        ),
      ),
      transformer: sequential(),
    );
    on<SignupNextRequested>(_onNext, transformer: sequential());
    on<SignupBackRequested>(
      (e, emit) =>
          emit(state.copyWith(step: SignupStep.identity, errors: const {})),
      transformer: sequential(),
    );
    on<SignupSubmitted>(_onSubmitted, transformer: droppable());
  }

  final SubmitApplicationUseCase _submit;
  final ValidateApplicationUseCase _validate;
  final PickDocumentPhotoUseCase _pickPhoto;

  Future<void> _onDocumentRequested(
    SignupDocumentRequested event,
    Emitter<SignupState> emit,
  ) async {
    final result = await _pickPhoto(
      PickPhotoParams(
        source: event.source,
        frontCamera:
            event.kind == DocumentKind.photo &&
            event.source == PhotoSource.camera,
      ),
    );
    switch (result) {
      case Success(:final value):
        if (value == null) return;
        emit(
          state.copyWith(
            documents: {...state.documents, event.kind: value},
            errors: const {},
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(status: SignupStatus.failure, failure: failure));
        emit(state.copyWith(status: SignupStatus.initial));
    }
  }

  void _onDocumentRemoved(
    SignupDocumentRemoved event,
    Emitter<SignupState> emit,
  ) {
    emit(
      state.copyWith(
        documents: {...state.documents}..remove(event.kind),
        expiries: {...state.expiries}..remove(event.kind),
        errors: const {},
      ),
    );
  }

  void _onNext(SignupNextRequested event, Emitter<SignupState> emit) {
    final errors = _validate.identity(
      firstName: state.firstName,
      lastName: state.lastName,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    emit(state.copyWith(step: SignupStep.documents, errors: const {}));
  }

  Future<void> _onSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    if (state.isBusy) return;
    final errors = {
      ..._validate.documents(state.documents.keys.toSet()),
      ..._validate.expiries(
        documents: state.documents.keys.toSet(),
        expiries: state.expiries.keys.toSet(),
      ),
    };
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    emit(state.copyWith(status: SignupStatus.saving));
    final result = await _submit(
      DriverApplication(
        firstName: state.firstName,
        lastName: state.lastName,
        zone: state.zone,
        vehicle: state.vehicle,
        documents: state.documents,
        expiries: state.expiries,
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
