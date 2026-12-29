import 'package:express_client/data/datasources/ride/api_ride_remote_data_source.dart';
import 'package:express_client/data/datasources/ride/ride_closed_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

Map<String, dynamic> delivery(
  String status, {
  List<Map<String, dynamic>> offers = const [],
  Map<String, dynamic>? driver,
}) => {
  'data': {
    'id': 42,
    'status': status,
    'pickup': {'lat': 5.4, 'lng': -3.99},
    'offers': offers,
    'driver': driver,
  },
};

Map<String, dynamic> offer(int id, int price) => {
  'id': id,
  'price': price,
  'pickup_eta_s': 250,
  'driver': {
    'name': 'Kouassi Y.',
    'vehicle': 'moto',
    'rating': 4.8,
    'deliveries_count': 120,
  },
};

void main() {
  late RoutedServer server;
  late ApiRideRemoteDataSource source;

  setUp(() {
    server = RoutedServer();
    source = ApiRideRemoteDataSource(
      server.dio(),
      pollEvery: const Duration(milliseconds: 5),
    );
  });

  test(
    'offres : émet à chaque changement puis s\'arrête une fois la course lancée',
    () async {
      server
        ..on('GET client/deliveries/42', delivery('requested'))
        ..on(
          'GET client/deliveries/42',
          delivery('negotiating', offers: [offer(1, 1300)]),
        )
        ..on(
          'GET client/deliveries/42',
          delivery('negotiating', offers: [offer(1, 1300), offer(2, 1400)]),
        )
        ..on('GET client/deliveries/42', delivery('accepted'));
      final lists = await source
          .watchOffers(orderId: '42', price: 1350)
          .toList();
      expect(lists.map((l) => l.length), [0, 1, 2, 0]);
      expect(lists[1].single.etaMinutes, 5);
      expect(lists[1].single.rating, 4.8);
      expect(lists[1].single.driverName, 'Kouassi Y.');
    },
  );

  test('suivi : étapes de la course jusqu\'à la livraison', () async {
    Map<String, dynamic> driver(double lat) => {
      'position': {'lat': lat, 'lng': -4.0},
      'eta_s': 600,
    };
    server
      ..on(
        'GET client/deliveries/42',
        delivery('to_pickup', driver: driver(5.31)),
      )
      ..on(
        'GET client/deliveries/42',
        delivery('delivering', driver: driver(5.33)),
      )
      ..on(
        'GET client/deliveries/42',
        delivery('delivered', driver: driver(5.34)),
      );
    final snapshots = await source
        .watchTracking(orderId: '42', path: const [])
        .toList();
    expect(snapshots.map((s) => s.stageCode), [
      'to_pickup',
      'delivering',
      'delivered',
    ]);
    expect(snapshots.first.etaMinutes, 10);
    expect(snapshots.first.position.latitude, 5.31);
  });

  test('suivi : une course annulée ferme le flux par une erreur', () async {
    server.on('GET client/deliveries/42', delivery('cancelled'));
    expect(
      source.watchTracking(orderId: '42', path: const []).toList(),
      throwsA(isA<RideClosedException>()),
    );
  });

  test('offres : une demande expirée ferme le flux par une erreur', () async {
    server.on('GET client/deliveries/42', delivery('cancelled'));
    expect(
      source.watchOffers(orderId: '42', price: 1500).toList(),
      throwsA(isA<RideClosedException>()),
    );
  });

  test('accepter une offre et annuler appellent les bonnes routes', () async {
    server
      ..on('POST client/deliveries/42/offers/7/accept', <String, dynamic>{})
      ..on('POST client/deliveries/42/cancel', <String, dynamic>{});
    await source.acceptOffer(orderId: '42', offerId: '7');
    await source.cancel('42');
    expect(server.requests.map((r) => r.path), [
      'client/deliveries/42/offers/7/accept',
      'client/deliveries/42/cancel',
    ]);
    // Motif exigé par le serveur dès qu'un livreur a été choisi.
    expect(
      (server.requests.last.data as Map<String, dynamic>)['reason'],
      isNotEmpty,
    );
  });

  test('note du livreur envoyée ; une note déjà enregistrée passe', () async {
    server.on('POST client/deliveries/42/rating', <String, dynamic>{});
    await source.rateDriver(orderId: '42', score: 5);
    expect(server.requests.last.data, {'score': 5});
    server.routes.clear();
    server.on('POST client/deliveries/42/rating', {
      'code': 'already_rated',
    }, status: 409);
    await expectLater(source.rateDriver(orderId: '42', score: 5), completes);
  });

  test(
    'relit une course pour la reprendre : lieux, tracé, prix et livreur',
    () async {
      server.on('GET client/deliveries/42', {
        'data': {
          ...delivery('to_pickup')['data'] as Map<String, dynamic>,
          'pickup': {'lat': 5.32, 'lng': -4.02, 'address': 'Plateau'},
          'dropoff': {'lat': 5.40, 'lng': -3.99, 'address': 'Angré'},
          'polyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
          'proposed_price': 1500,
          'final_price': 1700,
          'driver': {
            'name': 'Yao K.',
            'rating': 4.8,
            'vehicle': 'moto',
            'eta_s': 300,
          },
        },
      });
      final ride = await source.open('42');
      expect(ride.statusCode, 'to_pickup');
      expect(ride.pickup.name, 'Plateau');
      expect(ride.path, hasLength(3));
      expect(ride.price, 1700);
      expect(ride.driver?.driverName, 'Yao K.');
      expect(ride.driver?.etaMinutes, 5);
    },
  );
}
