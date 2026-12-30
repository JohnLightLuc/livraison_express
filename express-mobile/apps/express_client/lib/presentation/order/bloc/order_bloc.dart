import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/order/geo_point.dart';
import '../../../domain/entities/order/order_draft.dart';
import '../../../domain/entities/order/order_field.dart';
import '../../../domain/usecases/contact/pick_contact_phone_use_case.dart';
import '../../../domain/usecases/order/compute_price_range_use_case.dart';
import '../../../domain/usecases/order/get_current_place_use_case.dart';
import '../../../domain/usecases/order/get_quote_params.dart';
import '../../../domain/usecases/order/get_quote_use_case.dart';
import '../../../domain/usecases/order/place_order_use_case.dart';
import '../../../domain/usecases/order/resolve_place_use_case.dart';
import '../../../domain/usecases/order/search_places_params.dart';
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
    this._getCurrentPlace,
    this._resolvePlace,
    this._getQuote,
    this._placeOrder,
    this._computeRange,
    this._validate,
    this._pickContact,
  ) : super(const OrderState()) {
    on<OrderStarted>(_onStarted, transformer: restartable());
    on<OrderQueryChanged>(_onQueryChanged, transformer: restartable());
    on<OrderFieldFocused>(
      (e, emit) => emit(state.copyWith(activeField: e.field)),
      transformer: sequential(),
    );
    on<OrderCurrentPlaceChosen>(
      _onCurrentPlaceChosen,
      transformer: sequential(),
    );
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
    // Un nouvel appui remplace un sélecteur fermé sans réponse du système.
    on<OrderContactRequested>(_onContactRequested, transformer: restartable());
    on<OrderDetailsSubmitted>(_onDetailsSubmitted, transformer: sequential());
    on<OrderPriceStepped>(_onPriceStepped, transformer: sequential());
    on<OrderSubmitted>(_onSubmitted, transformer: droppable());
  }

  static const Duration _debounce = Duration(milliseconds: 350);
  static const int _minQueryLength = 3;

  final SearchPlacesUseCase _searchPlaces;
  final GetCurrentPlaceUseCase _getCurrentPlace;
  final ResolvePlaceUseCase _resolvePlace;
  final GetQuoteUseCase _getQuote;
  final PlaceOrderUseCase _placeOrder;
  final ComputePriceRangeUseCase _computeRange;
  final ValidateOrderUseCase _validate;
  final PickContactPhoneUseCase _pickContact;

  Future<void> _onStarted(OrderStarted event, Emitter<OrderState> emit) async {
    // La position se cherche pendant l'affichage des lieux populaires
    // (locaux, sans requête facturée).
    emit(state.copyWith(isLocating: true));
    final located = _getCurrentPlace(const NoParams());
    await _search('', emit);
    final result = await located;
    if (emit.isDone) return;
    if (result case Success(:final value) when value != null) {
      emit(
        state.copyWith(
          currentPlace: value,
          pickup: state.pickup == null ? value : null,
          pickupIsCurrent: state.pickup == null ? true : null,
          isLocating: false,
        ),
      );
    } else {
      emit(state.copyWith(isLocating: false));
    }
  }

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
        status: selected?.name != event.text ? OrderStatus.editing : null,
        clearQuote: selected?.name != event.text,
      ),
    );
    final text = event.text.trim();
    if (text.length < _minQueryLength) {
      await _search('', emit);
      return;
    }
    emit(state.copyWith(isSearching: true));
    // Anti-rebond : seule la dernière frappe d'une rafale lance une requête.
    await Future<void>.delayed(_debounce);
    if (emit.isDone) return;
    await _search(text, emit);
  }

  Future<void> _search(String query, Emitter<OrderState> emit) async {
    final origin = state.currentPlace ?? state.pickup;
    final result = await _searchPlaces(
      SearchPlacesParams(
        query: query,
        origin: origin == null
            ? null
            : GeoPoint(origin.latitude, origin.longitude),
      ),
    );
    if (emit.isDone) return;
    if (result case Success(:final value)) {
      emit(state.copyWith(suggestions: value, isSearching: false));
    } else {
      emit(state.copyWith(isSearching: false));
    }
  }

  void _onCurrentPlaceChosen(
    OrderCurrentPlaceChosen event,
    Emitter<OrderState> emit,
  ) {
    final current = state.currentPlace;
    if (current == null) return;
    emit(
      state.copyWith(
        pickup: current,
        pickupIsCurrent: true,
        activeField: OrderField.dropoff,
        errors: const {},
        status: OrderStatus.editing,
        clearQuote: true,
      ),
    );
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
            // Un autre lieu rend l'ancienne estimation caduque.
            status: OrderStatus.editing,
            clearQuote: true,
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
        final mode = value.pick(state.mode);
        final range = _computeRange.forQuote(value, mode);
        emit(
          state.copyWith(
            status: OrderStatus.quoted,
            quote: value,
            mode: mode,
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
    if (!quote.availableModes.contains(event.mode)) return;
    final range = _computeRange.forQuote(quote, event.mode);
    emit(
      state.copyWith(mode: event.mode, range: range, price: range.recommended),
    );
  }

  Future<void> _onContactRequested(
    OrderContactRequested event,
    Emitter<OrderState> emit,
  ) async {
    final result = await _pickContact(const NoParams());
    if (emit.isDone) return;
    switch (result) {
      case Success(value: null):
        break;
      case Success(value: final phone?):
        // Un numéro étranger ou incomplet s'affiche, à corriger par le client.
        emit(
          state.copyWith(
            recipientPhone: phone,
            errors: _validate.recipient(phone),
          ),
        );
      case ErrorResult(:final failure):
        // Repasse par « editing » pour qu'un second échec soit aussi signalé.
        emit(state.copyWith(status: OrderStatus.editing));
        emit(state.copyWith(status: OrderStatus.failure, failure: failure));
    }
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
        quoteId: state.quote?.id ?? '',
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
