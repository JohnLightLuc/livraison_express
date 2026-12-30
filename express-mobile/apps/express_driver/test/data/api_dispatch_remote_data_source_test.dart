import 'package:dio/dio.dart';
import 'package:express_driver/data/datasources/job/api_dispatch_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/api_wallet_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/insufficient_credit_exception.dart';
import 'package:express_driver/data/datasources/job/offer_not_chosen_exception.dart';
import 'package:express_driver/data/datasources/job/position_data_source.dart';
import 'package:express_driver/data/datasources/job/ride_closed_exception.dart';
import 'package:express_driver/data/datasources/job/too_far_exception.dart';
import 'package:express_driver/data/models/job/delivery_proof_model.dart';
import 'package:express_driver/data/models/job/geo_point_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

class FakePosition implements PositionDataSource {
  int released = 0;

  @override
  Future<GeoPointModel> current() async => const GeoPointModel(5.35, -4.02);

  @override
  Future<void> release() async => released++;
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
  // Exemple de la documentation Google : trois points.
  'polyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
};

void main() {
  late RoutedServer server;
  const poll = Duration(milliseconds: 5);

  setUp(() => server = RoutedServer());

  group('demandes', () {
    test(
      'passe en ligne avec la position et le sac, lit les demandes puis repasse hors ligne',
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
        final first = await source.watchRequests(insulatedBag: true).first;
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
        expect(first.path, hasLength(3));
        expect(first.path.first.latitude, 38.5);
        final online = server.requests.first.data as Map<String, dynamic>;
        expect(online, {
          'online': true,
          'lat': 5.35,
          'lng': -4.02,
          'insulated_bag': true,
        });
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final last = server.requests.last;
        expect(last.path, 'driver/availability');
        expect((last.data as Map<String, dynamic>)['online'], false);
      },
    );
  });

  group('écoute', () {
    bool offline(RequestOptions r) =>
        r.path == 'driver/availability' &&
        (r.data as Map<String, dynamic>)['online'] == false;

    test(
      'une écoute remplacée s’arrête sans repasser le livreur hors ligne',
      () async {
        server
          ..on('PUT driver/availability', <String, dynamic>{})
          ..on('GET driver/requests', {'data': <Object>[]})
          ..on('PUT driver/location', <String, dynamic>{});
        final position = FakePosition();
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          position,
          pollEvery: poll,
        );
        final old = source.watchRequests(insulatedBag: false).listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final next = source.watchRequests(insulatedBag: false).listen((_) {});
        await old.cancel();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(server.requests.where(offline), isEmpty);
        expect(position.released, 0);

        await next.cancel();
        expect(server.requests.where(offline), hasLength(1));
        expect(position.released, 1);
      },
    );

    test('une panne passagère du serveur ne coupe pas l’écoute', () async {
      server
        ..on('PUT driver/availability', <String, dynamic>{})
        ..on('GET driver/requests', {'message': ''}, status: 503)
        ..on('GET driver/requests', {
          'data': [request(7)],
        })
        ..on('PUT driver/location', <String, dynamic>{});
      final source = ApiDispatchRemoteDataSource(
        server.dio(),
        FakePosition(),
        pollEvery: poll,
      );
      final first = await source.watchRequests(insulatedBag: false).first;
      expect(first.id, '7');
    });

    test('un refus du serveur arrête l’écoute et repasse hors ligne', () async {
      server
        ..on('PUT driver/availability', <String, dynamic>{})
        ..on('GET driver/requests', {'message': ''}, status: 403);
      final position = FakePosition();
      final source = ApiDispatchRemoteDataSource(
        server.dio(),
        position,
        pollEvery: poll,
      );
      await expectLater(
        source.watchRequests(insulatedBag: false),
        emitsError(isA<DioException>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(server.requests.where(offline), hasLength(1));
      expect(position.released, 1);
    });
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
        ..on('POST driver/requests/7/offers', {
          'data': {'choose_in_s': 0},
        }, status: 201)
        ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404);
      final source = ApiDispatchRemoteDataSource(
        server.dio(),
        FakePosition(),
        pollEvery: poll,
      );
      await source.watchRequests(insulatedBag: false).first;
      expect(
        source.accept(requestId: '7', price: 1350),
        throwsA(isA<OfferNotChosenException>()),
      );
    });

    test(
      'accepter : attend la fin du délai de choix du client, pas celle de la demande',
      () async {
        server
          ..on('POST driver/requests/7/offers', {
            'data': {'choose_in_s': 1},
          }, status: 201)
          ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404)
          ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404)
          ..on('GET driver/deliveries/7', <String, dynamic>{}, status: 404)
          ..on('GET driver/deliveries/7', {
            'data': {'status': 'to_pickup'},
          });
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          FakePosition(),
          pollEvery: poll,
        );
        await source.accept(requestId: '7', price: 1350);
        expect(
          server.requests.where((r) => r.path == 'driver/deliveries/7'),
          hasLength(4),
        );
      },
    );

    test('étape refusée car le client a annulé : course fermée', () async {
      server
        ..on('POST driver/deliveries/7/pickup', {
          'code': 'invalid_status',
        }, status: 409)
        ..on('GET driver/deliveries/7', {
          'data': {'status': 'cancelled'},
        });
      final source = ApiDispatchRemoteDataSource(
        server.dio(),
        FakePosition(),
        pollEvery: poll,
      );
      expect(source.advance('7'), throwsA(isA<RideClosedException>()));
    });

    test(
      'étapes : retrait + départ, puis livraison avec position, code et règlement',
      () async {
        server
          ..on('POST driver/deliveries/7/pickup', <String, dynamic>{})
          ..on('POST driver/deliveries/7/depart', {
            'data': {'requires_code': true, 'requires_photo': false},
          })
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
        expect(picked.requiresCode, isTrue);
        expect(picked.requiresPhoto, isFalse);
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

  test('disponibilité lue sur le compte', () async {
    server.on('GET me', {
      'data': {
        'driver': {'is_online': true, 'has_insulated_bag': true},
      },
    });
    final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
    final value = await source.availability();
    expect(value.online, isTrue);
    expect(value.hasInsulatedBag, isTrue);
  });

  test('livraison trop loin de la destination : TooFarException', () async {
    server.on('POST driver/deliveries/7/deliver', {
      'code': 'too_far',
      'distance_m': 9800,
      'maximum_m': 150,
    }, status: 422);
    final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
    // Reprise d'une course déjà partie vers la destination.
    server.on('GET driver/deliveries', {
      'data': [
        {...request(7), 'status': 'delivering', 'final_price': 1500},
      ],
    });
    await source.ongoing();
    await expectLater(
      source.advance('7'),
      throwsA(
        isA<TooFarException>()
            .having((e) => e.distanceMeters, 'distance', 9800)
            .having((e) => e.maximumMeters, 'maximum', 150),
      ),
    );
  });

  group('reprise', () {
    test('aucune course ouverte : null', () async {
      server.on('GET driver/deliveries', {'data': <dynamic>[]});
      final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
      expect(await source.ongoing(), isNull);
      expect(server.requests.single.queryParameters, {'state': 'ongoing'});
    });

    test(
      'colis récupéré sans départ signalé : reprend vers la livraison, seul le départ reste',
      () async {
        server
          ..on('GET driver/deliveries', {
            'data': [
              {
                ...request(7),
                'status': 'picked_up',
                'final_price': 1500,
                'requires_code': false,
                'requires_photo': false,
              },
            ],
          })
          ..on('POST driver/deliveries/7/depart', {
            'data': {'requires_code': false},
          });
        final source = ApiDispatchRemoteDataSource(
          server.dio(),
          FakePosition(),
        );
        final job = await source.ongoing();
        expect(job!.price, 1500);
        expect(job.progress.stageCode, 'to_dropoff');
        expect(job.request.id, '7');
        expect(job.request.path, hasLength(3));
        final next = await source.advance('7');
        expect(next.stageCode, 'to_dropoff');
        expect(server.requests.map((r) => r.path), [
          'driver/deliveries',
          'driver/deliveries/7/depart',
        ]);
      },
    );

    test('course choisie mais pas démarrée : elle est démarrée', () async {
      server
        ..on('GET driver/deliveries', {
          'data': [
            {...request(7), 'status': 'accepted', 'final_price': 1400},
          ],
        })
        ..on('POST driver/deliveries/7/start', <String, dynamic>{});
      final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
      final job = await source.ongoing();
      expect(job!.progress.stageCode, 'to_pickup');
      expect(server.requests.last.path, 'driver/deliveries/7/start');
    });
  });

  group('note du client', () {
    test('envoie la note de la course livrée', () async {
      server.on('POST driver/deliveries/7/rating', <String, dynamic>{});
      final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
      await source.rateClient(jobId: '7', score: 4);
      expect(server.requests.single.data, {'score': 4});
    });

    test('une note déjà enregistrée n’est pas une erreur', () async {
      server.on('POST driver/deliveries/7/rating', {
        'code': 'already_rated',
      }, status: 409);
      final source = ApiDispatchRemoteDataSource(server.dio(), FakePosition());
      await expectLater(source.rateClient(jobId: '7', score: 4), completes);
    });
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
