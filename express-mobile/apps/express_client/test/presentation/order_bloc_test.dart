import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/order/delivery_mode.dart';
import 'package:express_client/domain/entities/order/order_draft.dart';
import 'package:express_client/domain/entities/order/order_field.dart';
import 'package:express_client/domain/entities/order/order_form_error.dart';
import 'package:express_client/domain/entities/order/place.dart';
import 'package:express_client/domain/entities/order/place_suggestion.dart';
import 'package:express_client/domain/entities/order/placed_order.dart';
import 'package:express_client/domain/entities/order/price_range.dart';
import 'package:express_client/domain/entities/order/route_quote.dart';
import 'package:express_client/domain/usecases/contact/pick_contact_phone_use_case.dart';
import 'package:express_client/domain/usecases/order/compute_price_range_use_case.dart';
import 'package:express_client/domain/usecases/order/get_current_place_use_case.dart';
import 'package:express_client/domain/usecases/order/get_quote_params.dart';
import 'package:express_client/domain/usecases/order/get_quote_use_case.dart';
import 'package:express_client/domain/usecases/order/place_order_use_case.dart';
import 'package:express_client/domain/usecases/order/resolve_place_use_case.dart';
import 'package:express_client/domain/usecases/order/search_places_params.dart';
import 'package:express_client/domain/usecases/order/search_places_use_case.dart';
import 'package:express_client/domain/usecases/order/validate_order_use_case.dart';
import 'package:express_client/presentation/order/bloc/order_bloc.dart';
import 'package:express_client/presentation/order/bloc/order_event.dart';
import 'package:express_client/presentation/order/bloc/order_state.dart';
import 'package:express_client/presentation/order/bloc/order_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSearch extends Mock implements SearchPlacesUseCase {}

class MockCurrent extends Mock implements GetCurrentPlaceUseCase {}

class MockResolve extends Mock implements ResolvePlaceUseCase {}

class MockQuote extends Mock implements GetQuoteUseCase {}

class MockPickContact extends Mock implements PickContactPhoneUseCase {}

class MockPlace extends Mock implements PlaceOrderUseCase {}

const a = Place(
  id: 'a',
  name: 'Angré',
  area: 'Cocody',
  latitude: 0,
  longitude: 0,
);
const b = Place(
  id: 'b',
  name: 'Plateau',
  area: 'Plateau',
  latitude: 1,
  longitude: 1,
);
const sa = PlaceSuggestion(id: 'a', title: 'Angré', subtitle: 'Cocody');
const sb = PlaceSuggestion(id: 'b', title: 'Plateau', subtitle: 'Plateau');
const quote = RouteQuote(
  distanceKm: 8.4,
  durationMinutes: 22,
  standardPrice: 1350,
);

void main() {
  late MockSearch search;
  late MockCurrent current;
  late MockResolve resolve;
  late MockQuote getQuote;
  late MockPlace placeOrder;
  late MockPickContact pickContact;

  setUpAll(() {
    registerFallbackValue(sa);
    registerFallbackValue(const SearchPlacesParams(query: ''));
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetQuoteParams(pickup: a, dropoff: b));
    registerFallbackValue(
      const OrderDraft(
        pickup: a,
        dropoff: b,
        mode: DeliveryMode.standard,
        needsInsulatedBag: false,
        recipientPhone: '',
        price: 0,
      ),
    );
  });
  setUp(() {
    search = MockSearch();
    current = MockCurrent();
    resolve = MockResolve();
    when(() => current(any())).thenAnswer((_) async => const Success(null));
    getQuote = MockQuote();
    placeOrder = MockPlace();
    pickContact = MockPickContact();
    when(() => search(any())).thenAnswer((_) async => const Success([sa, sb]));
    when(() => resolve(sa)).thenAnswer((_) async => const Success(a));
    when(() => resolve(sb)).thenAnswer((_) async => const Success(b));
    when(() => getQuote(any())).thenAnswer((_) async => const Success(quote));
  });

  OrderBloc build() => OrderBloc(
    search,
    current,
    resolve,
    getQuote,
    placeOrder,
    const ComputePriceRangeUseCase(),
    const ValidateOrderUseCase(),
    pickContact,
  );

  void contactReturns(Result<String?> result) =>
      when(() => pickContact(any())).thenAnswer((_) async => result);

  blocTest<OrderBloc, OrderState>(
    'contact choisi : son numéro remplace la saisie',
    build: () {
      contactReturns(const Success('07 08 09 10 11'));
      return build();
    },
    seed: () => const OrderState(
      recipientPhone: '05',
      errors: {OrderFormError.recipientInvalid},
    ),
    act: (b) => b.add(const OrderContactRequested()),
    expect: () => const [OrderState(recipientPhone: '07 08 09 10 11')],
  );

  blocTest<OrderBloc, OrderState>(
    'contact étranger : numéro affiché avec une erreur',
    build: () {
      contactReturns(const Success('+33612345678'));
      return build();
    },
    act: (b) => b.add(const OrderContactRequested()),
    expect: () => const [
      OrderState(
        recipientPhone: '+33612345678',
        errors: {OrderFormError.recipientInvalid},
      ),
    ],
  );

  blocTest<OrderBloc, OrderState>(
    'répertoire refermé sans choix : la saisie reste',
    build: () {
      contactReturns(const Success(null));
      return build();
    },
    seed: () => const OrderState(recipientPhone: '0708'),
    act: (b) => b.add(const OrderContactRequested()),
    expect: () => <OrderState>[],
  );

  blocTest<OrderBloc, OrderState>(
    'répertoire indisponible : échec signalé, saisie gardée',
    build: () {
      contactReturns(const ErrorResult(UnknownFailure()));
      return build();
    },
    seed: () => const OrderState(recipientPhone: '0708'),
    act: (b) => b.add(const OrderContactRequested()),
    verify: (b) {
      expect(b.state.status, OrderStatus.failure);
      expect(b.state.recipientPhone, '0708');
    },
  );

  Future<void> pickRoute(OrderBloc bloc) async {
    bloc.add(const OrderQueryChanged(field: OrderField.pickup, text: ''));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const OrderPlaceSelected(sa));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const OrderPlaceSelected(sb));
    await Future<void>.delayed(Duration.zero);
  }

  blocTest<OrderBloc, OrderState>(
    'trajet incomplet : erreur et aucun appel',
    build: build,
    act: (b) => b.add(const OrderRouteSubmitted()),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.errors, {OrderFormError.routeIncomplete});
      verifyNever(() => getQuote(any()));
    },
  );

  blocTest<OrderBloc, OrderState>(
    'départ puis destination choisis : estimation, prix recommandé standard',
    build: build,
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
    },
    wait: const Duration(milliseconds: 20),
    verify: (bloc) {
      expect(bloc.state.pickup, a);
      expect(bloc.state.dropoff, b);
      expect(bloc.state.status, OrderStatus.quoted);
      expect(bloc.state.price, 1350);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'mode retiré par le serveur : repli sur le standard, et non sélectionnable',
    build: () {
      when(() => getQuote(any())).thenAnswer(
        (_) async => const Success(
          RouteQuote(
            distanceKm: 8.4,
            durationMinutes: 22,
            standardPrice: 1300,
            id: 'q1',
            modes: {
              DeliveryMode.urgent: PriceRange(
                recommended: 1700,
                min: 1200,
                max: 2550,
              ),
              DeliveryMode.standard: PriceRange(
                recommended: 1300,
                min: 950,
                max: 1950,
              ),
            },
          ),
        ),
      );
      return build();
    },
    act: (b) async {
      b.add(const OrderModeSelected(DeliveryMode.economy));
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
      await Future<void>.delayed(Duration.zero);
      b.add(const OrderModeSelected(DeliveryMode.economy));
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.mode, DeliveryMode.standard);
      expect(b.state.price, 1300);
      expect(b.state.quote!.availableModes, [
        DeliveryMode.urgent,
        DeliveryMode.standard,
      ]);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'changer de mode remet le prix au recommandé du nouveau mode',
    build: build,
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
      await Future<void>.delayed(Duration.zero);
      b
        ..add(const OrderPriceStepped(2))
        ..add(const OrderModeSelected(DeliveryMode.urgent));
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.mode, DeliveryMode.urgent);
      expect(b.state.price, 1750);
      expect(b.state.range!.min, 1250);
      expect(b.state.range!.max, 2650);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'le prix reste dans la fourchette',
    build: build,
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
      await Future<void>.delayed(Duration.zero);
      for (var i = 0; i < 40; i++) {
        b.add(const OrderPriceStepped(-1));
      }
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) => expect(b.state.price, 950),
  );

  blocTest<OrderBloc, OrderState>(
    'destinataire invalide : pas de validation ; valide : detailsConfirmed',
    build: build,
    act: (b) async {
      b.add(const OrderDetailsSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(b.state.errors, {OrderFormError.recipientInvalid});
      b
        ..add(const OrderRecipientChanged('0708091011'))
        ..add(const OrderDetailsSubmitted());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) => expect(b.state.status, OrderStatus.detailsConfirmed),
  );

  blocTest<OrderBloc, OrderState>(
    'envoi : la commande est enregistrée avec le prix proposé',
    build: () {
      when(() => placeOrder(any())).thenAnswer(
        (_) async => const Success(
          PlacedOrder(id: 'o1', price: 1350, mode: DeliveryMode.standard),
        ),
      );
      return build();
    },
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
      await Future<void>.delayed(Duration.zero);
      b.add(const OrderSubmitted());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.status, OrderStatus.placed);
      expect(b.state.placedOrder?.id, 'o1');
    },
  );

  blocTest<OrderBloc, OrderState>(
    'échec réseau à l’estimation : status failure',
    build: () {
      when(
        () => getQuote(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.status, OrderStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );

  blocTest<OrderBloc, OrderState>(
    'au démarrage, la position actuelle devient le lieu de retrait',
    build: () {
      when(() => current(any())).thenAnswer((_) async => const Success(a));
      return build();
    },
    act: (b) => b.add(const OrderStarted()),
    wait: const Duration(milliseconds: 30),
    verify: (bloc) {
      expect(bloc.state.pickup, a);
      expect(bloc.state.pickupIsCurrent, isTrue);
      expect(bloc.state.currentPlace, a);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'au démarrage, la recherche de position est signalée jusqu’à la réponse',
    build: () {
      when(() => current(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Success(null);
      });
      return build();
    },
    act: (b) async {
      b.add(const OrderStarted());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(b.state.isLocating, isTrue);
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.isLocating, isFalse);
      expect(bloc.state.pickup, isNull);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'taper dans le champ efface le départ « ma position »',
    build: () {
      when(() => current(any())).thenAnswer((_) async => const Success(a));
      return build();
    },
    act: (b) async {
      b.add(const OrderStarted());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      b.add(const OrderQueryChanged(field: OrderField.pickup, text: 'Rue'));
    },
    wait: const Duration(milliseconds: 500),
    verify: (bloc) {
      expect(bloc.state.pickup, isNull);
      expect(bloc.state.pickupIsCurrent, isFalse);
    },
  );

  blocTest<OrderBloc, OrderState>(
    'recherche : moins de 3 caractères = aucun appel ; rafale de frappes = un seul appel',
    build: build,
    act: (b) async {
      b
        ..add(const OrderQueryChanged(field: OrderField.dropoff, text: 'ab'))
        ..add(const OrderQueryChanged(field: OrderField.dropoff, text: 'pla'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      b
        ..add(const OrderQueryChanged(field: OrderField.dropoff, text: 'plat'))
        ..add(
          const OrderQueryChanged(field: OrderField.dropoff, text: 'plate'),
        );
    },
    wait: const Duration(milliseconds: 700),
    verify: (_) {
      verify(() => search(const SearchPlacesParams(query: 'plate'))).called(1);
      verifyNever(() => search(const SearchPlacesParams(query: 'pla')));
      verifyNever(() => search(const SearchPlacesParams(query: 'plat')));
    },
  );

  blocTest<OrderBloc, OrderState>(
    "changer la destination après une estimation l'invalide (pas d'ancien prix)",
    build: build,
    act: (b) async {
      await pickRoute(b);
      b.add(const OrderRouteSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(b.state.status, OrderStatus.quoted);
      b
        ..add(const OrderFieldFocused(OrderField.dropoff))
        ..add(const OrderPlaceSelected(sb));
    },
    wait: const Duration(milliseconds: 60),
    verify: (bloc) {
      expect(bloc.state.status, OrderStatus.editing);
      expect(bloc.state.quote, isNull);
      expect(bloc.state.range, isNull);
    },
  );
}
