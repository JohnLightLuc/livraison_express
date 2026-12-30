import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/photo_source.dart';
import '../../../domain/entities/job/delivery_proof.dart';
import '../../../domain/entities/job/job_request.dart';
import '../../../domain/entities/job/job_stage.dart';
import '../../../domain/entities/job/ongoing_job.dart';
import '../../../domain/usecases/auth/pick_document_photo_use_case.dart';
import '../../../domain/usecases/auth/pick_photo_params.dart';
import '../../../domain/usecases/job/accept_job_params.dart';
import '../../../domain/usecases/job/accept_job_use_case.dart';
import '../../../domain/usecases/job/advance_job_params.dart';
import '../../../domain/usecases/job/advance_job_use_case.dart';
import '../../../domain/usecases/job/go_online_use_case.dart';
import '../../../domain/usecases/job/open_navigation_use_case.dart';
import '../../../domain/usecases/job/rate_client_params.dart';
import '../../../domain/usecases/job/rate_client_use_case.dart';
import '../../../domain/usecases/job/read_availability_use_case.dart';
import '../../../domain/usecases/job/resume_job_use_case.dart';
import '../../../domain/usecases/job/watch_job_requests_params.dart';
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
    this._rateClient,
    this._resume,
    this._readAvailability,
    this._openNavigation,
  ) : super(const DispatchState()) {
    on<DispatchStarted>(_onStarted, transformer: droppable());
    on<DispatchOnlineToggled>(_onOnlineToggled, transformer: restartable());
    on<DispatchInsulatedBagToggled>(_onBagToggled, transformer: sequential());
    on<DispatchRequestDeclined>(_onDeclined, transformer: sequential());
    on<DispatchRequestExpired>(_onDeclined, transformer: sequential());
    on<DispatchCounterStepped>(_onCounterStepped, transformer: sequential());
    on<DispatchRequestAccepted>(_onAccepted, transformer: droppable());
    on<DispatchJobAdvanced>(_onAdvanced, transformer: droppable());
    on<DispatchClientRated>(_onClientRated, transformer: sequential());
    on<DispatchJobFinished>(_onFinished, transformer: droppable());
    on<DispatchProofPhotoRequested>(_onProofPhoto, transformer: droppable());
    on<DispatchNavigationRequested>(_onNavigate, transformer: droppable());
  }

  final GoOnlineUseCase _goOnline;
  final WatchJobRequestsUseCase _watchRequests;
  final AcceptJobUseCase _accept;
  final AdvanceJobUseCase _advance;
  final PickDocumentPhotoUseCase _pickPhoto;
  final RateClientUseCase _rateClient;
  final ResumeJobUseCase _resume;
  final ReadAvailabilityUseCase _readAvailability;
  final OpenNavigationUseCase _openNavigation;

  /// Vrai tant que les demandes sont écoutées.
  bool _listening = false;

  /// Demandes déjà refusées ou expirées : on ne les propose plus.
  final Set<String> _dismissed = {};

  /// Un livreur resté en ligne (appli fermée ou redémarrée) le redevient.
  Future<void> _onStarted(
    DispatchStarted event,
    Emitter<DispatchState> emit,
  ) async {
    if (state.isOnline) return;
    final result = await _readAvailability(const NoParams());
    if (result case Success(:final value) when !state.isOnline) {
      emit(state.copyWith(hasInsulatedBag: value.hasInsulatedBag));
      if (value.online) add(const DispatchOnlineToggled(true));
    }
  }

  Future<void> _onOnlineToggled(
    DispatchOnlineToggled event,
    Emitter<DispatchState> emit,
  ) async {
    final bag = state.hasInsulatedBag;
    if (!event.online) {
      emit(DispatchState(hasInsulatedBag: bag));
      return;
    }
    final credit = await _goOnline(const NoParams());
    if (credit case ErrorResult(:final failure)) {
      emit(
        DispatchState(
          status: DispatchStatus.failure,
          failure: failure,
          hasInsulatedBag: bag,
        ),
      );
      emit(DispatchState(hasInsulatedBag: bag));
      return;
    }
    // Une course restée ouverte (appli redémarrée) reprend là où elle en était :
    // tant qu'elle n'est pas livrée, le serveur n'envoie pas d'autre demande.
    final resumed = await _resume(const NoParams());
    final job = resumed is Success<OngoingJob?> ? resumed.value : null;
    emit(
      job == null
          ? DispatchState(status: DispatchStatus.waiting, hasInsulatedBag: bag)
          : DispatchState(
              status: DispatchStatus.ongoing,
              request: job.request,
              counterPrice: job.price,
              stage: job.progress.stage,
              requiresCode: job.progress.requiresCode,
              requiresPhoto: job.progress.requiresPhoto,
              hasInsulatedBag: bag,
            ),
    );
    _listening = true;
    try {
      await _watch(emit, bag);
    } finally {
      _listening = false;
    }
    // L'écoute s'est arrêtée sur une erreur : le livreur n'est plus en ligne,
    // l'interrupteur doit le montrer.
    if (!emit.isDone && state.status == DispatchStatus.failure) {
      emit(DispatchState(hasInsulatedBag: bag));
    }
  }

  Future<void> _watch(Emitter<DispatchState> emit, bool bag) =>
      emit.forEach<Result<JobRequest>>(
        _watchRequests(WatchJobRequestsParams(insulatedBag: bag)),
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
          // Une coupure ne fait pas perdre la course en cours.
          ErrorResult(:final failure)
              when state.status == DispatchStatus.ongoing ||
                  state.status == DispatchStatus.delivered =>
            state.copyWith(failure: failure),
          ErrorResult(:final failure) => DispatchState(
            status: DispatchStatus.failure,
            failure: failure,
            hasInsulatedBag: bag,
          ),
        },
      );

  /// Le choix ne compte qu'au passage en ligne : on ne le change pas en route.
  void _onBagToggled(
    DispatchInsulatedBagToggled event,
    Emitter<DispatchState> emit,
  ) {
    if (state.isOnline) return;
    emit(state.copyWith(hasInsulatedBag: event.hasBag));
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
    // Efface l'échec précédent : le même refus, renvoyé à nouveau, doit se
    // réafficher à chaque appui.
    emit(state.copyWith(isAdvancing: true));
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
            requiresCode: value.requiresCode,
            requiresPhoto: value.requiresPhoto,
            isAdvancing: false,
          ),
        );
      case ErrorResult(:final failure) when failure is RideClosedFailure:
        emit(state.copyWith(status: DispatchStatus.failure, failure: failure));
        emit(
          DispatchState(
            status: DispatchStatus.waiting,
            hasInsulatedBag: state.hasInsulatedBag,
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(failure: failure, isAdvancing: false));
    }
  }

  /// Itinéraire vers le retrait, puis vers la livraison une fois le colis récupéré.
  Future<void> _onNavigate(
    DispatchNavigationRequested event,
    Emitter<DispatchState> emit,
  ) async {
    final request = state.request;
    if (request == null || state.status != DispatchStatus.ongoing) return;
    final target = state.stage == JobStage.toPickup
        ? request.pickup
        : request.dropoff;
    final result = await _openNavigation(target);
    if (result case ErrorResult(:final failure)) {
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

  void _onClientRated(DispatchClientRated event, Emitter<DispatchState> emit) {
    if (state.status != DispatchStatus.delivered || state.isRating) return;
    emit(state.copyWith(clientRating: event.score));
  }

  /// La note du client est obligatoire : sans elle, le décompte reste affiché.
  Future<void> _onFinished(
    DispatchJobFinished event,
    Emitter<DispatchState> emit,
  ) async {
    final request = state.request;
    if (state.status != DispatchStatus.delivered ||
        request == null ||
        state.clientRating == 0) {
      return;
    }
    emit(state.copyWith(isRating: true));
    final result = await _rateClient(
      RateClientParams(jobId: request.id, score: state.clientRating),
    );
    if (result case ErrorResult(:final failure)) {
      emit(state.copyWith(isRating: false, failure: failure));
      return;
    }
    emit(
      DispatchState(
        status: DispatchStatus.waiting,
        hasInsulatedBag: state.hasInsulatedBag,
      ),
    );
    // L'écoute a pu s'arrêter sur une coupure pendant la course : on la relance.
    if (!_listening) add(const DispatchOnlineToggled(true));
  }
}
