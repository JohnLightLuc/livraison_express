import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/ride/driver_offer.dart';
import '../../../domain/entities/ride/open_ride_stage.dart';
import '../../../domain/entities/ride/ride_stage.dart';
import '../../../domain/entities/ride/tracking_snapshot.dart';
import '../../../domain/usecases/ride/accept_offer_params.dart';
import '../../../domain/usecases/ride/accept_offer_use_case.dart';
import '../../../domain/usecases/ride/cancel_ride_use_case.dart';
import '../../../domain/usecases/ride/open_ride_use_case.dart';
import '../../../domain/usecases/ride/rate_driver_params.dart';
import '../../../domain/usecases/ride/rate_driver_use_case.dart';
import '../../../domain/usecases/ride/watch_offers_params.dart';
import '../../../domain/usecases/ride/watch_offers_use_case.dart';
import '../../../domain/usecases/ride/watch_tracking_params.dart';
import '../../../domain/usecases/ride/watch_tracking_use_case.dart';
import 'ride_event.dart';
import 'ride_state.dart';
import 'ride_status.dart';

/// BLoC d'une course : offres des livreurs, acceptation, suivi jusqu'à la livraison.
@injectable
class RideBloc extends Bloc<RideEvent, RideState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  RideBloc(
    this._watchOffers,
    this._acceptOffer,
    this._watchTracking,
    this._cancel,
    this._rateDriver,
    this._openRide,
  ) : super(const RideState()) {
    on<RideStarted>(_onStarted, transformer: restartable());
    on<RideResumed>(_onResumed, transformer: restartable());
    on<RideOfferAccepted>(_onOfferAccepted, transformer: droppable());
    on<RideCancelRequested>(_onCancelRequested, transformer: droppable());
    on<RideDriverRated>(_onDriverRated, transformer: sequential());
    on<RideFinishRequested>(_onFinishRequested, transformer: droppable());
  }

  final WatchOffersUseCase _watchOffers;
  final AcceptOfferUseCase _acceptOffer;
  final WatchTrackingUseCase _watchTracking;
  final CancelRideUseCase _cancel;
  final RateDriverUseCase _rateDriver;
  final OpenRideUseCase _openRide;

  Future<void> _onStarted(RideStarted event, Emitter<RideState> emit) async {
    emit(
      RideState(
        orderId: event.orderId,
        path: event.path,
        price: event.price,
        pickup: event.pickup,
        dropoff: event.dropoff,
      ),
    );
    await _watchOffersOf(event.orderId, event.price, emit);
  }

  /// Relit la course puis reprend l'écoute adaptée à son étape.
  Future<void> _onResumed(RideResumed event, Emitter<RideState> emit) async {
    emit(RideState(status: RideStatus.opening, orderId: event.orderId));
    final result = await _openRide(event.orderId);
    switch (result) {
      case ErrorResult(:final failure):
        emit(state.copyWith(status: RideStatus.failure, failure: failure));
      case Success(value: final ride):
        final base = RideState(
          orderId: ride.orderId,
          path: ride.path,
          price: ride.price,
          pickup: ride.pickup,
          dropoff: ride.dropoff,
          acceptedOffer: ride.driver,
        );
        switch (ride.stage) {
          case OpenRideStage.searching:
            emit(base);
            await _watchOffersOf(ride.orderId, ride.price, emit);
          case OpenRideStage.tracking:
            emit(base.copyWith(status: RideStatus.tracking));
            await _track(emit);
          case OpenRideStage.delivered:
            emit(base.copyWith(status: RideStatus.delivered));
          case OpenRideStage.closed:
            emit(base.copyWith(status: RideStatus.cancelled));
        }
    }
  }

  Future<void> _watchOffersOf(
    String orderId,
    int price,
    Emitter<RideState> emit,
  ) async {
    await emit.forEach<Result<List<DriverOffer>>>(
      _watchOffers(
        WatchOffersParams(orderId: orderId, price: price),
      ).takeWhile((_) => state.status == RideStatus.searching),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(offers: value),
        ErrorResult(:final failure) => _failed(failure),
      },
    );
  }

  Future<void> _onOfferAccepted(
    RideOfferAccepted event,
    Emitter<RideState> emit,
  ) async {
    if (state.status != RideStatus.searching) return;
    emit(state.copyWith(status: RideStatus.accepting));
    final result = await _acceptOffer(
      AcceptOfferParams(orderId: state.orderId, offerId: event.offer.id),
    );
    switch (result) {
      case ErrorResult(:final failure):
        emit(state.copyWith(status: RideStatus.failure, failure: failure));
        return;
      case Success():
        emit(
          state.copyWith(
            status: RideStatus.tracking,
            acceptedOffer: event.offer,
            price: event.offer.price,
          ),
        );
    }
    await _track(emit);
  }

  Future<void> _track(Emitter<RideState> emit) async {
    await emit.forEach<Result<TrackingSnapshot>>(
      _watchTracking(
        WatchTrackingParams(orderId: state.orderId, path: state.path),
      ).takeWhile((_) => state.status == RideStatus.tracking),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(
          snapshot: value,
          status: value.stage == RideStage.delivered
              ? RideStatus.delivered
              : RideStatus.tracking,
        ),
        ErrorResult(:final failure) => _failed(failure),
      },
    );
  }

  Future<void> _onCancelRequested(
    RideCancelRequested event,
    Emitter<RideState> emit,
  ) async {
    final result = await _cancel(state.orderId);
    switch (result) {
      case Success():
        emit(state.copyWith(status: RideStatus.cancelled));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: RideStatus.failure, failure: failure));
    }
  }

  void _onDriverRated(RideDriverRated event, Emitter<RideState> emit) {
    if (state.status != RideStatus.delivered || state.isRating) return;
    emit(state.copyWith(driverRating: event.score));
  }

  /// La note du livreur est obligatoire : sans elle, la course reste ouverte.
  Future<void> _onFinishRequested(
    RideFinishRequested event,
    Emitter<RideState> emit,
  ) async {
    if (state.status != RideStatus.delivered || state.driverRating == 0) {
      return;
    }
    emit(state.copyWith(isRating: true));
    final result = await _rateDriver(
      RateDriverParams(orderId: state.orderId, score: state.driverRating),
    );
    switch (result) {
      case Success():
        emit(state.copyWith(status: RideStatus.finished, isRating: false));
      case ErrorResult(:final failure):
        emit(state.copyWith(isRating: false, failure: failure));
    }
  }

  /// Une course fermée par le serveur se termine comme une annulation.
  RideState _failed(Failure failure) => failure is RideClosedFailure
      ? state.copyWith(status: RideStatus.cancelled)
      : state.copyWith(status: RideStatus.failure, failure: failure);
}
