import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/ride/driver_offer.dart';
import '../../../domain/entities/ride/ride_stage.dart';
import '../../../domain/entities/ride/tracking_snapshot.dart';
import '../../../domain/usecases/ride/accept_offer_params.dart';
import '../../../domain/usecases/ride/accept_offer_use_case.dart';
import '../../../domain/usecases/ride/cancel_ride_use_case.dart';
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
  ) : super(const RideState()) {
    on<RideStarted>(_onStarted, transformer: restartable());
    on<RideOfferAccepted>(_onOfferAccepted, transformer: droppable());
    on<RideCancelRequested>(_onCancelRequested, transformer: droppable());
  }

  final WatchOffersUseCase _watchOffers;
  final AcceptOfferUseCase _acceptOffer;
  final WatchTrackingUseCase _watchTracking;
  final CancelRideUseCase _cancel;

  Future<void> _onStarted(RideStarted event, Emitter<RideState> emit) async {
    emit(
      RideState(orderId: event.orderId, path: event.path, price: event.price),
    );
    await emit.forEach<Result<List<DriverOffer>>>(
      _watchOffers(
        WatchOffersParams(orderId: event.orderId, price: event.price),
      ).takeWhile((_) => state.status == RideStatus.searching),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(offers: value),
        ErrorResult(:final failure) => state.copyWith(
          status: RideStatus.failure,
          failure: failure,
        ),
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
        ErrorResult(:final failure) => state.copyWith(
          status: RideStatus.failure,
          failure: failure,
        ),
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
}
