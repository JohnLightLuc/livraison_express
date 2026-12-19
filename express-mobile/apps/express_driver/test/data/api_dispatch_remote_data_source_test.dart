import 'package:express_driver/data/datasources/job/api_dispatch_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/api_wallet_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/insufficient_credit_exception.dart';
import 'package:express_driver/data/datasources/job/offer_not_chosen_exception.dart';
import 'package:express_driver/data/datasources/job/position_data_source.dart';
import 'package:express_driver/data/models/job/delivery_proof_model.dart';
import 'package:express_driver/data/models/job/geo_point_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

class FakePosition implements PositionDataSource {
  @override
  Future<GeoPointModel> current() async => const GeoPointModel(5.35, -4.02);
}

Map<String, dynamic> request(int id, {int? myOffer, int respondIn = 30}) => {
  'id': id,
  'pickup': {'lat': 5.4, 'lng': -3.99, 'address': 'Angré, Cocody'},
  'dropoff': {'lat': 5.32, 'lng': -4.02, 'address': 'Plateau'},
  'distance_m': 8400,
  'duration_s': 1290,
  'needs_insulated_bag': true,
  'price': 1350,
  'min_price': 1000,
  'max_price': 2000,
  'price_step': 25,
  'my_offer': myOffer,
  'respond_in_s': respondIn,
};

void main() {
  late RoutedServer server;
  const poll = Duration(milliseconds: 5);

  setUp(() => server = RoutedServer());

  group('demandes', () {
    test(
      'passe en ligne avec la position, lit les demandes puis repasse hors ligne',
      () async {
        server
          ..on('PUT driver/availability', <String, dynamic>{})
          ..on('GET driver/requests', {
            'data': [request(7), request(8, myOffer: 1400)],
          })
          ..on('PUT driver/location', <String, dynamic>{});
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          FakePosition(),
          pollEvery: poll,
        );
        final first = await source.watchRequests().first;
        expect(first.id, '7');
        expect(first.pickupName, 'Angré, Cocody');
        expect(first.distanceKm, 8.4);
        expect(first.durationMinutes, 22);
        expect(first.clientPrice, 1350);
        expect(first.minPrice, 1000);
        expect(first.maxPrice, 2000);
        expect(first.priceStep, 25);
        expect(first.needsInsulatedBag, isTrue);
        expect(first.expiresInSeconds, 30);
        final online = server.requests.first.data as Map<String, dynamic>;
        expect(online, {'online': true, 'lat': 5.35, 'lng': -4.02});
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final last = server.requests.last;
        expect(last.path, 'driver/availability');
        expect((last.data as Map<String, dynamic>)['online'], false);
      },
    );
  });

  group('course', () {
    test(
      'accepter : envoie le prix, attend le choix du client puis démarre',
      () async {
        server
          ..on(
            'POST driver/requests/7/offers',
            <String, dynamic>{},
            status: 201,
          )
          ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404)
          ..on('GET driver/deliveries/7', {
            'data': {'status': 'accepted'},
          })
          ..on('POST driver/deliveries/7/start', <String, dynamic>{});
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          FakePosition(),
          pollEvery: poll,
        );
        await source.accept(requestId: '7', price: 1400);
        expect(server.requests.map((r) => '${r.method} ${r.path}'), [
          'POST driver/requests/7/offers',
          'GET driver/deliveries/7',
          'GET driver/deliveries/7',
          'POST driver/deliveries/7/start',
        ]);
        expect(
          (server.requests.first.data as Map<String, dynamic>)['price'],
          1400,
        );
      },
    );

    test('accepter : le client ne choisit pas ce livreur', () async {
      server
        ..on('GET driver/requests', {
          'data': [request(7, respondIn: 0)],
        })
        ..on('PUT driver/availability', <String, dynamic>{})
        ..on('PUT driver/location', <String, dynamic>{})
        ..on('POST driver/requests/7/offers', <String, dynamic>{}, status: 201)
        ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404);
      final source = ApiDispatchRemoteDataSource(
        server.dio(),
        FakePosition(),
        pollEvery: poll,
      );
      await source.watchRequests().first;
      expect(
        source.accept(requestId: '7', price: 1350),
        throwsA(isA<OfferNotChosenException>()),
      );
    });

    test(
      'étapes : retrait + départ, puis livraison avec position, code et règlement',
      () async {
        server
          ..on('POST driver/deliveries/7/pickup', <String, dynamic>{})
          ..on('POST driver/deliveries/7/depart', <String, dynamic>{})
          ..on('POST driver/deliveries/7/deliver', {
            'data': {
              'settlement': {'cash': 1350, 'fee': 150, 'net': 1200},
            },
          });
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          FakePosition(),
          pollEvery: poll,
        );
        final picked = await source.advance('7');
        expect(picked.stageCode, 'to_dropoff');
        final done = await source.advance(
          '7',
          proof: const DeliveryProofModel(code: '1234'),
        );
        expect(done.stageCode, 'delivered');
        expect(done.cashCollected, 1350);
        expect(done.commission, 150);
        expect(server.requests.map((r) => r.path), [
          'driver/deliveries/7/pickup',
          'driver/deliveries/7/depart',
          'driver/deliveries/7/deliver',
        ]);
      },
    );
  });

  group('portefeuille', () {
    Map<String, dynamic> wallet({required bool can}) => {
      'data': {
        'balance': 4200,
        'min_credit': 500,
        'can_receive_requests': can,
        'today': {'deliveries': 3, 'cash': 4000, 'fees': 400, 'net': 3600},
        'transactions': [
          {'id': 1, 'type': 'recharge', 'amount': 5000},
          {'id': 2, 'type': 'fee', 'amount': -150},
        ],
      },
    };

    test('lit le solde, les gains du jour et les mouvements', () async {
      server.on('GET driver/wallet', wallet(can: true));
      final source = ApiWalletRemoteDataSource(server.dio());
      final model = await source.watchWallet().first;
      expect(model.balance, 4200);
      expect(model.todayEarnings, 3600);
      expect(model.todayDeliveries, 3);
      expect(model.transactions.map((t) => t.isRecharge), [true, false]);
      expect(model.transactions.last.amount, -150);
    });

    test('crédit insuffisant : refus de passer en ligne', () async {
      server.on('GET driver/wallet', wallet(can: false));
      final source = ApiWalletRemoteDataSource(server.dio());
      expect(
        source.ensureCredit(),
        throwsA(isA<InsufficientCreditException>()),
      );
    });
  });
}
