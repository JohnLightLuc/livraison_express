import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/photo_source.dart';
import '../../../domain/entities/job/delivery_proof.dart';
import '../../../domain/entities/job/job_request.dart';
import '../../../domain/entities/job/job_stage.dart';
import '../../../domain/usecases/auth/pick_document_photo_use_case.dart';
import '../../../domain/usecases/auth/pick_photo_params.dart';
import '../../../domain/usecases/job/accept_job_params.dart';
import '../../../domain/usecases/job/accept_job_use_case.dart';
import '../../../domain/usecases/job/advance_job_params.dart';
import '../../../domain/usecases/job/advance_job_use_case.dart';
import '../../../domain/usecases/job/go_online_use_case.dart';
import '../../../domain/usecases/job/watch_job_requests_use_case.dart';
import 'dispatch_event.dart';
import 'dispatch_state.dart';
import 'dispatch_status.dart';

/// BLoC de l'activité du livreur : en ligne, demandes, contre-offre, course.
@injectable
class DispatchBloc extends Bloc<DispatchEvent, DispatchState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  DispatchBloc(
    this._goOnline,
    this._watchRequests,
    this._accept,
    this._advance,
    this._pickPhoto,
  ) : super(const DispatchState()) {
    on<DispatchOnlineToggled>(_onOnlineToggled, transformer: restartable());
    on<DispatchRequestDeclined>(_onDeclined, transformer: sequential());
    on<DispatchRequestExpired>(_onDeclined, transformer: sequential());
    on<DispatchCounterStepped>(_onCounterStepped, transformer: sequential());
    on<DispatchRequestAccepted>(_onAccepted, transformer: droppable());
    on<DispatchJobAdvanced>(_onAdvanced, transformer: droppable());
    on<DispatchJobFinished>(_onFinished, transformer: sequential());
    on<DispatchProofPhotoRequested>(_onProofPhoto, transformer: droppable());
  }

  final GoOnlineUseCase _goOnline;
  final WatchJobRequestsUseCase _watchRequests;
  final AcceptJobUseCase _accept;
  final AdvanceJobUseCase _advance;
  final PickDocumentPhotoUseCase _pickPhoto;

  /// Demandes déjà refusées ou expirées : on ne les propose plus.
  final Set<String> _dismissed = {};

  Future<void> _onOnlineToggled(
    DispatchOnlineToggled event,
    Emitter<DispatchState> emit,
  ) async {
    if (!event.online) {
      emit(const DispatchState());
      return;
    }
    final credit = await _goOnline(const NoParams());
    if (credit case ErrorResult(:final failure)) {
      emit(DispatchState(status: DispatchStatus.failure, failure: failure));
      emit(const DispatchState());
      return;
    }
    emit(const DispatchState(status: DispatchStatus.waiting));
    await emit.forEach<Result<JobRequest>>(
      _watchRequests(),
      onData: (result) => switch (result) {
        Success(:final value)
            when state.status == DispatchStatus.waiting &&
                !_dismissed.contains(value.id) =>
          state.copyWith(
            status: DispatchStatus.offered,
            request: value,
            counterPrice: value.clientPrice,
          ),
        Success() => state,
        ErrorResult(:final failure) => DispatchState(
          status: DispatchStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  void _onDeclined(DispatchEvent event, Emitter<DispatchState> emit) {
    final current = state.request;
    if (state.status != DispatchStatus.offered || current == null) return;
    _dismissed.add(current.id);
    emit(state.copyWith(status: DispatchStatus.waiting, clearRequest: true));
  }

  void _onCounterStepped(
    DispatchCounterStepped event,
    Emitter<DispatchState> emit,
  ) {
    final request = state.request;
    if (request == null || state.status != DispatchStatus.offered) return;
    final next = (state.counterPrice + event.steps * request.step).clamp(
      request.minPrice,
      request.maxPrice,
    );
    emit(state.copyWith(counterPrice: next));
  }

  Future<void> _onAccepted(
    DispatchRequestAccepted event,
    Emitter<DispatchState> emit,
  ) async {
    final request = state.request;
    if (request == null || state.status != DispatchStatus.offered) return;
    emit(state.copyWith(status: DispatchStatus.accepting));
    final result = await _accept(
      AcceptJobParams(requestId: request.id, price: state.counterPrice),
    );
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: DispatchStatus.ongoing,
            stage: JobStage.toPickup,
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(status: DispatchStatus.failure, failure: failure));
        emit(
          state.copyWith(status: DispatchStatus.waiting, clearRequest: true),
        );
    }
  }

  Future<void> _onAdvanced(
    DispatchJobAdvanced event,
    Emitter<DispatchState> emit,
  ) async {
    final request = state.request;
    if (request == null || state.status != DispatchStatus.ongoing) return;
    final result = await _advance(
      AdvanceJobParams(
        jobId: request.id,
        proof: DeliveryProof(code: event.code, photoPath: state.proofPhotoPath),
      ),
    );
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            stage: value.stage,
            status: value.stage == JobStage.delivered
                ? DispatchStatus.delivered
                : DispatchStatus.ongoing,
            settlement: value.settlement,
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onProofPhoto(
    DispatchProofPhotoRequested event,
    Emitter<DispatchState> emit,
  ) async {
    final result = await _pickPhoto(
      const PickPhotoParams(source: PhotoSource.camera),
    );
    if (result case Success(:final value?)) {
      emit(state.copyWith(proofPhotoPath: value));
    }
  }

  void _onFinished(DispatchJobFinished event, Emitter<DispatchState> emit) {
    if (state.status != DispatchStatus.delivered) return;
    emit(const DispatchState(status: DispatchStatus.waiting));
  }
}
