import 'package:core/core.dart';
import 'package:express_driver/data/datasources/config/api_config_remote_data_source.dart';
import 'package:express_driver/data/datasources/payment/api_payment_remote_data_source.dart';
import 'package:express_driver/data/datasources/payment/payment_page_launcher.dart';
import 'package:express_driver/data/repositories/recharge_repository_impl.dart';
import 'package:express_driver/domain/entities/recharge/deposit_number.dart';
import 'package:express_driver/domain/entities/recharge/online_recharge.dart';
import 'package:express_driver/domain/entities/recharge/payment_method.dart';
import 'package:express_driver/domain/entities/recharge/payment_status.dart';
import 'package:express_driver/domain/entities/recharge/recharge_options.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

class FakePageLauncher implements PaymentPageLauncher {
  bool opens = true;
  final List<String> urls = [];

  @override
  Future<bool> open(String url) async {
    urls.add(url);
    return opens;
  }
}

Map<String, Object> payment(String status) => {
  'data': {
    'id': 'p1',
    'amount': 5000,
    'method': 'wave',
    'status': status,
    'checkout_url': 'https://pay.test/p1',
  },
};

void main() {
  late RoutedServer server;
  late FakePageLauncher launcher;
  late RechargeRepositoryImpl repository;

  setUp(() {
    server = RoutedServer();
    launcher = FakePageLauncher();
    repository = RechargeRepositoryImpl(
      ApiConfigRemoteDataSource(server.dio()),
      ApiPaymentRemoteDataSource(
        server.dio(),
        pollEvery: Duration.zero,
        maxPolls: 5,
      ),
      launcher,
    );
  });

  test('les moyens de recharge viennent du serveur', () async {
    server.on('GET driver/config', {
      'support': {'phone': '+2250700000000'},
      'recharge': {
        'deposit_numbers': [
          {'label': 'Wave', 'number': '+2250700000001'},
        ],
        'online': {
          'min': 500,
          'max': 500000,
          'methods': [
            {'value': 'wave', 'label': 'Wave'},
          ],
        },
      },
    });
    expect(
      await repository.readOptions(),
      const Success(
        RechargeOptions(
          depositNumbers: [
            DepositNumber(label: 'Wave', number: '+2250700000001'),
          ],
          online: OnlineRecharge(
            minimum: 500,
            maximum: 500000,
            methods: [PaymentMethod(id: 'wave', label: 'Wave')],
          ),
        ),
      ),
    );
  });

  test('serveur sans paiement en ligne, puis hors connexion', () async {
    expect(
      await repository.readOptions(),
      const ErrorResult<RechargeOptions>(NetworkFailure()),
    );
    server.on('GET driver/config', {'support': <String, Object>{}});
    expect(
      await repository.readOptions(),
      const Success(RechargeOptions(depositNumbers: [])),
    );
  });

  test('payer crée le paiement et ouvre sa page', () async {
    server.on('POST driver/payments', payment('pending'), status: 201);
    expect(
      await repository.pay(amount: 5000, methodId: 'wave'),
      const Success('p1'),
    );
    expect(server.requests.single.data, {'amount': 5000, 'method': 'wave'});
    expect(launcher.urls, ['https://pay.test/p1']);

    launcher.opens = false;
    expect(
      await repository.pay(amount: 5000, methodId: 'wave'),
      const ErrorResult<String>(NotFoundFailure()),
    );
  });

  test('refus du serveur : chaque cause a son échec', () async {
    Future<Result<String>> pay() =>
        repository.pay(amount: 5000, methodId: 'wave');
    expect(await pay(), const ErrorResult<String>(NetworkFailure()));
    server
      ..on('POST driver/payments', {'code': 'payment_unavailable'}, status: 503)
      ..on('POST driver/payments', <String, Object>{}, status: 429)
      ..on('POST driver/payments', <String, Object>{}, status: 422);
    expect(await pay(), const ErrorResult<String>(ServerFailure()));
    expect(await pay(), const ErrorResult<String>(RateLimitedFailure()));
    expect(await pay(), const ErrorResult<String>(UnknownFailure()));
    expect(launcher.urls, isEmpty);
  });

  test("le suivi s'arrête au résultat, malgré une erreur passagère", () async {
    server
      ..on('GET driver/payments/p1', payment('pending'))
      ..on('GET driver/payments/p1', <String, Object>{}, status: 500)
      ..on('GET driver/payments/p1', payment('inconnu'))
      ..on('GET driver/payments/p1', payment('succeeded'));
    expect(await repository.watchPayment('p1').take(1).toList(), [
      PaymentStatus.pending,
    ]);
  });

  test('paiement réussi : dernier état émis', () async {
    server
      ..on('GET driver/payments/p1', payment('pending'))
      ..on('GET driver/payments/p1', <String, Object>{}, status: 500)
      ..on('GET driver/payments/p1', payment('succeeded'));
    expect(await repository.watchPayment('p1').toList(), [
      PaymentStatus.pending,
      PaymentStatus.succeeded,
    ]);
    expect(server.requests, hasLength(3));
  });

  test(
    'refus du serveur (session expirée) : le suivi s’arrête aussitôt',
    () async {
      server
        ..on('GET driver/payments/p1', payment('pending'))
        ..on('GET driver/payments/p1', <String, Object>{}, status: 401);
      expect(await repository.watchPayment('p1').toList(), [
        PaymentStatus.pending,
      ]);
      expect(server.requests, hasLength(2));
    },
  );
}
