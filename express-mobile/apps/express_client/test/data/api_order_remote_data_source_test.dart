import 'package:express_client/data/datasources/order/api_order_remote_data_source.dart';
import 'package:express_client/data/models/order/place_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

void main() {
  late RoutedServer server;
  late ApiOrderRemoteDataSource source;

  const a = PlaceModel(
    id: 'a',
    name: 'Angré',
    area: 'Cocody',
    latitude: 5.4,
    longitude: -3.99,
  );
  const b = PlaceModel(
    id: 'b',
    name: 'Plateau',
    area: 'Plateau',
    latitude: 5.32,
    longitude: -4.02,
  );

  setUp(() {
    server = RoutedServer();
    source = ApiOrderRemoteDataSource(server.dio());
  });

  test(
    'recherche : lit les suggestions et réutilise le jeton de session',
    () async {
      server.on('GET client/places', {
        'data': [
          {
            'id': 'p1',
            'title': 'Pharmacie Angré',
            'subtitle': 'Cocody',
            'distance_m': 1200,
            'kind': 'health',
            'matches': [
              {'offset': 0, 'length': 4},
            ],
          },
        ],
      });
      final list = await source.searchPlaces('phar');
      await source.searchPlaces('pharm');
      expect(list.single.title, 'Pharmacie Angré');
      expect(list.single.kindCode, 'health');
      expect(list.single.distanceMeters, 1200);
      expect(list.single.matches.single.length, 4);
      final first = server.requests[0].queryParameters['session'];
      expect(first, isNotNull);
      expect(server.requests[1].queryParameters['session'], first);
    },
  );

  test(
    'choix d\'un lieu : coordonnées lues, nouvelle session ensuite',
    () async {
      server
        ..on('GET client/places', {'data': <dynamic>[]})
        ..on('GET client/places/p1', {
          'data': {
            'id': 'p1',
            'name': 'Angré',
            'area': 'Cocody',
            'lat': 5.4,
            'lng': -3.99,
          },
        });
      await source.searchPlaces('angre');
      final place = await source.resolvePlace('p1');
      await source.searchPlaces('plateau');
      expect(place.latitude, 5.4);
      expect(
        server.requests[2].queryParameters['session'],
        isNot(server.requests[0].queryParameters['session']),
      );
    },
  );

  test('devis : modes du serveur, durée arrondie, tracé décodé', () async {
    server.on('POST client/quotes', {
      'data': {
        'id': 'q-1',
        'distance_m': 8400,
        'duration_s': 1290,
        'polyline': '_p~iF~ps|U_ulLnnqC',
        'modes': [
          {'key': 'urgent', 'price': 1750, 'min': 1250, 'max': 2650},
          {'key': 'standard', 'price': 1350, 'min': 950, 'max': 2050},
        ],
      },
    });
    final quote = await source.quote(pickup: a, dropoff: b);
    expect(quote.id, 'q-1');
    expect(quote.distanceKm, 8.4);
    expect(quote.durationMinutes, 22);
    expect(quote.standardPrice, 1350);
    expect(quote.modes, hasLength(2));
    expect(quote.path, hasLength(2));
    final sent = server.requests.single.data as Map<String, dynamic>;
    expect(sent['vehicle'], 'moto');
    expect((sent['pickup'] as Map<String, dynamic>)['lat'], 5.4);
  });

  test('commande : envoie devis, adresses et numéro du destinataire', () async {
    server.on('POST client/deliveries', {
      'data': {'id': 42, 'mode': 'standard', 'proposed_price': 1350},
    });
    final order = await source.placeOrder(
      quoteId: 'q-1',
      pickupAddress: 'Angré, Cocody',
      dropoffAddress: 'Plateau',
      modeCode: 'standard',
      needsInsulatedBag: true,
      recipientPhone: '0708091011',
      price: 1350,
    );
    expect(order.id, '42');
    expect(order.price, 1350);
    final sent = server.requests.single.data as Map<String, dynamic>;
    expect(sent['quote_id'], 'q-1');
    expect(sent['recipient_phone'], '0708091011');
    expect(sent['needs_insulated_bag'], true);
  });
}
