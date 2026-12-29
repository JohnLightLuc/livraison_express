import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/order/geo_point.dart';
import 'package:express_client/domain/entities/order/place.dart';
import 'package:express_client/domain/entities/ride/driver_offer.dart';
import 'package:express_client/domain/entities/ride/open_ride.dart';
import 'package:express_client/domain/entities/ride/open_ride_stage.dart';
import 'package:express_client/domain/entities/ride/ride_stage.dart';
import 'package:express_client/domain/entities/ride/ride_vehicle.dart';
import 'package:express_client/domain/entities/ride/tracking_snapshot.dart';
import 'package:express_client/domain/usecases/ride/accept_offer_params.dart';
import 'package:express_client/domain/usecases/ride/accept_offer_use_case.dart';
import 'package:express_client/domain/usecases/ride/cancel_ride_use_case.dart';
import 'package:express_client/domain/usecases/ride/open_ride_use_case.dart';
import 'package:express_client/domain/usecases/ride/rate_driver_params.dart';
import 'package:express_client/domain/usecases/ride/rate_driver_use_case.dart';
import 'package:express_client/domain/usecases/ride/watch_offers_params.dart';
import 'package:express_client/domain/usecases/ride/watch_offers_use_case.dart';
import 'package:express_client/domain/usecases/ride/watch_tracking_params.dart';
import 'package:express_client/domain/usecases/ride/watch_tracking_use_case.dart';
import 'package:express_client/presentation/ride/bloc/ride_bloc.dart';
import 'package:express_client/presentation/ride/bloc/ride_event.dart';
import 'package:express_client/presentation/ride/bloc/ride_state.dart';
import 'package:express_client/presentation/ride/bloc/ride_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchOffers extends Mock implements WatchOffersUseCase {}

class MockAccept extends Mock implements AcceptOfferUseCase {}

class MockWatchTracking extends Mock implements WatchTrackingUseCase {}

class MockCancel extends Mock implements CancelRideUseCase {}

class MockRate extends Mock implements RateDriverUseCase {}

class MockOpen extends Mock implements OpenRideUseCase {}

const offer = DriverOffer(
  id: 'o1',
  driverName: 'Kouassi Y.',
  rating: 4.8,
  vehicle: RideVehicle.moto,
  etaMinutes: 4,
  price: 1500,
);
const path = [GeoPoint(5.3, -4.0), GeoPoint(5.4, -4.0)];
const wait = Duration(milliseconds: 30);

void main() {
  late MockWatchOffers watchOffers;
  late MockAccept accept;
  late MockWatchTracking watchTracking;
  late MockCancel cancel;
  late MockRate rate;
  late MockOpen open;
  late StreamController<Result<List<DriverOffer>>> offers;
  late StreamController<Result<TrackingSnapshot>> tracking;

  setUpAll(() {
    registerFallbackValue(const WatchOffersParams(orderId: '', price: 0));
    registerFallbackValue(const AcceptOfferParams(orderId: '', offerId: ''));
    registerFallbackValue(const WatchTrackingParams(orderId: '', path: []));
    registerFallbackValue(const RateDriverParams(orderId: '', score: 0));
  });
  setUp(() {
    watchOffers = MockWatchOffers();
    accept = MockAccept();
    watchTracking = MockWatchTracking();
    cancel = MockCancel();
    offers = StreamController<Result<List<DriverOffer>>>();
    tracking = StreamController<Result<TrackingSnapshot>>();
    rate = MockRate();
    open = MockOpen();
    when(() => rate(any())).thenAnswer((_) async => const Success(null));
    when(() => watchOffers(any())).thenAnswer((_) => offers.stream);
    when(() => watchTracking(any())).thenAnswer((_) => tracking.stream);
  });
  tearDown(() {
    unawaited(offers.close());
    unawaited(tracking.close());
  });

  RideBloc build() =>
      RideBloc(watchOffers, accept, watchTracking, cancel, rate, open);

  const started = RideStarted(orderId: 'order-1', path: path, price: 1500);

  blocTest<RideBloc, RideState>(
    'les offres reçues s’ajoutent à la liste',
    build: build,
    act: (b) async {
      b.add(started);
      await Future<void>.delayed(Duration.zero);
      offers.add(const Success([offer]));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.searching);
      expect(b.state.offers, [offer]);
    },
  );

  blocTest<RideBloc, RideState>(
    'accepter une offre lance le suivi puis la livraison',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      return build();
    },
    act: (b) async {
      b.add(started);
      await Future<void>.delayed(Duration.zero);
      b.add(const RideOfferAccepted(offer));
      await Future<void>.delayed(wait);
      tracking.add(
        const Success(
          TrackingSnapshot(
            stage: RideStage.toPickup,
            driverPosition: GeoPoint(5.3, -4.0),
            etaMinutes: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(b.state.status, RideStatus.tracking);
      tracking.add(
        const Success(
          TrackingSnapshot(
            stage: RideStage.delivered,
            driverPosition: GeoPoint(5.4, -4.0),
            etaMinutes: 0,
          ),
        ),
      );
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.delivered);
      expect(b.state.acceptedOffer, offer);
      verify(
        () =>
            accept(const AcceptOfferParams(orderId: 'order-1', offerId: 'o1')),
      ).called(1);
    },
  );

  blocTest<RideBloc, RideState>(
    'course fermée par le serveur pendant la recherche : status cancelled',
    build: build,
    act: (b) async {
      b.add(started);
      await Future<void>.delayed(Duration.zero);
      offers.add(const ErrorResult(RideClosedFailure('cancelled')));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.cancelled);
      expect(b.state.failure, isNull);
    },
  );

  blocTest<RideBloc, RideState>(
    'annulation : status cancelled',
    build: () {
      when(() => cancel(any())).thenAnswer((_) async => const Success(null));
      return build();
    },
    act: (b) async {
      b.add(started);
      await Future<void>.delayed(Duration.zero);
      b.add(const RideCancelRequested());
    },
    wait: wait,
    verify: (b) => expect(b.state.status, RideStatus.cancelled),
  );

  blocTest<RideBloc, RideState>(
    'échec de l’acceptation : status failure',
    build: () {
      when(
        () => accept(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    act: (b) async {
      b.add(started);
      await Future<void>.delayed(Duration.zero);
      b.add(const RideOfferAccepted(offer));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );

  Future<void> deliver(RideBloc b) async {
    b.add(started);
    await Future<void>.delayed(Duration.zero);
    b.add(const RideOfferAccepted(offer));
    await Future<void>.delayed(wait);
    tracking.add(
      const Success(
        TrackingSnapshot(
          stage: RideStage.delivered,
          driverPosition: GeoPoint(5.4, -4.0),
          etaMinutes: 0,
        ),
      ),
    );
    await Future<void>.delayed(wait);
  }

  blocTest<RideBloc, RideState>(
    'livrée : la note du livreur est obligatoire, puis la course est close',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      return build();
    },
    act: (b) async {
      await deliver(b);
      b.add(const RideFinishRequested());
      await Future<void>.delayed(wait);
      expect(b.state.status, RideStatus.delivered);
      b.add(const RideDriverRated(4));
      b.add(const RideFinishRequested());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.finished);
      verify(
        () => rate(const RateDriverParams(orderId: 'order-1', score: 4)),
      ).called(1);
    },
  );

  blocTest<RideBloc, RideState>(
    'note non envoyée : la course reste ouverte avec l’erreur',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(
        () => rate(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    act: (b) async {
      await deliver(b);
      b.add(const RideDriverRated(2));
      b.add(const RideFinishRequested());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.delivered);
      expect(b.state.failure, const NetworkFailure());
      expect(b.state.driverRating, 2);
      expect(b.state.isRating, isFalse);
    },
  );

  const plateau = Place(
    id: 'p',
    name: 'Plateau',
    area: 'Plateau',
    latitude: 5.32,
    longitude: -4.02,
  );
  const angre = Place(
    id: 'd',
    name: 'Angré',
    area: 'Cocody',
    latitude: 5.40,
    longitude: -3.99,
  );

  blocTest<RideBloc, RideState>(
    'reprise d’une course en recherche : écoute des offres avec son trajet',
    build: () {
      when(() => open('order-9')).thenAnswer(
        (_) async => const Success(
          OpenRide(
            orderId: 'order-9',
            stage: OpenRideStage.searching,
            pickup: plateau,
            dropoff: angre,
            path: path,
            price: 1700,
          ),
        ),
      );
      return build();
    },
    act: (b) async {
      b.add(const RideResumed('order-9'));
      await Future<void>.delayed(wait);
      offers.add(const Success([offer]));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.searching);
      expect(b.state.pickup, plateau);
      expect(b.state.price, 1700);
      expect(b.state.offers, [offer]);
      verify(
        () => watchOffers(
          const WatchOffersParams(orderId: 'order-9', price: 1700),
        ),
      ).called(1);
    },
  );

  blocTest<RideBloc, RideState>(
    'reprise d’une course en cours : suivi avec le livreur choisi',
    build: () {
      when(() => open('order-9')).thenAnswer(
        (_) async => const Success(
          OpenRide(
            orderId: 'order-9',
            stage: OpenRideStage.tracking,
            pickup: plateau,
            dropoff: angre,
            path: path,
            price: 1700,
            driver: offer,
          ),
        ),
      );
      return build();
    },
    act: (b) => b.add(const RideResumed('order-9')),
    wait: wait,
    verify: (b) {
      expect(b.state.status, RideStatus.tracking);
      expect(b.state.acceptedOffer, offer);
      verify(() => watchTracking(any())).called(1);
    },
  );

  blocTest<RideBloc, RideState>(
    'reprise impossible hors réseau : failure',
    build: () {
      when(
        () => open(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    act: (b) => b.add(const RideResumed('order-9')),
    verify: (b) {
      expect(b.state.status, RideStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );
}
