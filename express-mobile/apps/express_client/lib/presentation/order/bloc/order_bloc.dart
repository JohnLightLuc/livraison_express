import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/order/order_draft.dart';
import '../../../domain/entities/order/order_field.dart';
import '../../../domain/usecases/order/compute_price_range_use_case.dart';
import '../../../domain/usecases/order/get_quote_params.dart';
import '../../../domain/usecases/order/get_quote_use_case.dart';
import '../../../domain/usecases/order/place_order_use_case.dart';
import '../../../domain/usecases/order/resolve_place_use_case.dart';
import '../../../domain/usecases/order/search_places_use_case.dart';
import '../../../domain/usecases/order/validate_order_use_case.dart';
import 'order_event.dart';
import 'order_state.dart';
import 'order_status.dart';

/// BLoC de la commande d'une course : trajet, mode, destinataire, prix, envoi.
///
/// Un seul BLoC pour tout le parcours : le mode choisi sur l'écran du prix
/// reste synchronisé avec celui de l'écran « Qu'envoyez-vous ? ».
@injectable
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  OrderBloc(
    this._searchPlaces,
    this._resolvePlace,
    this._getQuote,
    this._placeOrder,
    this._computeRange,
    this._validate,
  ) : super(const OrderState()) {
    on<OrderStarted>(_onStarted, transformer: restartable());
    on<OrderQueryChanged>(_onQueryChanged, transformer: restartable());
    on<OrderPlaceSelected>(_onPlaceSelected, transformer: sequential());
    on<OrderRouteSubmitted>(_onRouteSubmitted, transformer: droppable());
    on<OrderModeSelected>(_onModeSelected, transformer: sequential());
    on<OrderInsulatedToggled>(
      (e, emit) => emit(state.copyWith(needsInsulatedBag: e.value)),
      transformer: sequential(),
    );
    on<OrderRecipientChanged>(
      (e, emit) =>
          emit(state.copyWith(recipientPhone: e.value, errors: const {})),
      transformer: sequential(),
    );
    on<OrderDetailsSubmitted>(_onDetailsSubmitted, transformer: sequential());
    on<OrderPriceStepped>(_onPriceStepped, transformer: sequential());
    on<OrderSubmitted>(_onSubmitted, transformer: droppable());
  }

  final SearchPlacesUseCase _searchPlaces;
  final ResolvePlaceUseCase _resolvePlace;
  final GetQuoteUseCase _getQuote;
  final PlaceOrderUseCase _placeOrder;
  final ComputePriceRangeUseCase _computeRange;
  final ValidateOrderUseCase _validate;

  Future<void> _onStarted(OrderStarted event, Emitter<OrderState> emit) =>
      _search('', emit);

  Future<void> _onQueryChanged(
    OrderQueryChanged event,
    Emitter<OrderState> emit,
  ) async {
    final isPickup = event.field == OrderField.pickup;
    final selected = isPickup ? state.pickup : state.dropoff;
    emit(
      state.copyWith(
        activeField: event.field,
        clearPickup: isPickup && selected?.name != event.text,
        clearDropoff: !isPickup && selected?.name != event.text,
        errors: const {},
      ),
    );
    await _search(event.text, emit);
  }

  Future<void> _search(String query, Emitter<OrderState> emit) async {
    final result = await _searchPlaces(query);
    if (result case Success(:final value)) {
      emit(state.copyWith(suggestions: value));
    }
  }

  Future<void> _onPlaceSelected(
    OrderPlaceSelected event,
    Emitter<OrderState> emit,
  ) async {
    final isPickup = state.activeField == OrderField.pickup;
    final result = await _resolvePlace(event.place);
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            pickup: isPickup ? value : null,
            dropoff: isPickup ? null : value,
            activeField: isPickup ? OrderField.dropoff : OrderField.pickup,
            errors: const {},
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(status: OrderStatus.failure, failure: failure));
    }
  }

  Future<void> _onRouteSubmitted(
    OrderRouteSubmitted event,
    Emitter<OrderState> emit,
  ) async {
    final errors = _validate.route(
      pickup: state.pickup,
      dropoff: state.dropoff,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    emit(state.copyWith(status: OrderStatus.quoting));
    final result = await _getQuote(
      GetQuoteParams(pickup: state.pickup!, dropoff: state.dropoff!),
    );
    switch (result) {
      case Success(:final value):
        final range = _computeRange(
          standardPrice: value.standardPrice,
          mode: state.mode,
        );
        emit(
          state.copyWith(
            status: OrderStatus.quoted,
            quote: value,
            range: range,
            price: range.recommended,
          ),
        );
      case ErrorResult(:final failure):
        emit(state.copyWith(status: OrderStatus.failure, failure: failure));
    }
  }

  void _onModeSelected(OrderModeSelected event, Emitter<OrderState> emit) {
    final quote = state.quote;
    if (quote == null) {
      emit(state.copyWith(mode: event.mode));
      return;
    }
    final range = _computeRange(
      standardPrice: quote.standardPrice,
      mode: event.mode,
    );
    emit(
      state.copyWith(mode: event.mode, range: range, price: range.recommended),
    );
  }

  void _onDetailsSubmitted(
    OrderDetailsSubmitted event,
    Emitter<OrderState> emit,
  ) {
    final errors = _validate.recipient(state.recipientPhone);
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    // Repasse par « editing » pour que chaque validation soit un changement.
    emit(state.copyWith(status: OrderStatus.editing, errors: const {}));
    emit(state.copyWith(status: OrderStatus.detailsConfirmed));
  }

  void _onPriceStepped(OrderPriceStepped event, Emitter<OrderState> emit) {
    final range = state.range;
    if (range == null) return;
    final next = (state.price + event.steps * ComputePriceRangeUseCase.step)
        .clamp(range.min, range.max);
    emit(state.copyWith(price: next));
  }

  Future<void> _onSubmitted(
    OrderSubmitted event,
    Emitter<OrderState> emit,
  ) async {
    final pickup = state.pickup;
    final dropoff = state.dropoff;
    final range = state.range;
    if (pickup == null ||
        dropoff == null ||
        range == null ||
        !range.contains(state.price)) {
      return;
    }
    emit(state.copyWith(status: OrderStatus.placing));
    final result = await _placeOrder(
      OrderDraft(
        pickup: pickup,
        dropoff: dropoff,
        mode: state.mode,
        needsInsulatedBag: state.needsInsulatedBag,
        recipientPhone: state.recipientPhone,
        price: state.price,
      ),
    );
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(status: OrderStatus.placed, placedOrder: value));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: OrderStatus.failure, failure: failure));
    }
  }
}
