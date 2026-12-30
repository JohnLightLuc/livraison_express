import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/recharge/online_recharge.dart';
import 'package:express_driver/domain/entities/recharge/payment_method.dart';
import 'package:express_driver/domain/entities/recharge/payment_status.dart';
import 'package:express_driver/domain/entities/recharge/recharge_options.dart';
import 'package:express_driver/domain/usecases/recharge/pay_recharge_params.dart';
import 'package:express_driver/domain/usecases/recharge/pay_recharge_use_case.dart';
import 'package:express_driver/domain/usecases/recharge/read_recharge_options_use_case.dart';
import 'package:express_driver/domain/usecases/recharge/watch_payment_use_case.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_bloc.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_event.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_state.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReadOptions extends Mock implements ReadRechargeOptionsUseCase {}

class MockPay extends Mock implements PayRechargeUseCase {}

class MockWatchPayment extends Mock implements WatchPaymentUseCase {}

const options = RechargeOptions(
  depositNumbers: [],
  online: OnlineRecharge(
    minimum: 500,
    maximum: 500000,
    methods: [PaymentMethod(id: 'wave', label: 'Wave')],
  ),
);
const params = PayRechargeParams(amount: 5000, methodId: 'wave');
const filled = RechargeState(
  status: RechargeStatus.editing,
  options: options,
  amount: 5000,
  methodId: 'wave',
);

void main() {
  late MockReadOptions readOptions;
  late MockPay pay;
  late MockWatchPayment watchPayment;
  late StreamController<PaymentStatus> payment;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(params);
  });
  setUp(() {
    readOptions = MockReadOptions();
    pay = MockPay();
    watchPayment = MockWatchPayment();
    payment = StreamController<PaymentStatus>();
    when(
      () => readOptions(any()),
    ).thenAnswer((_) async => const Success(options));
    when(() => pay(any())).thenAnswer((_) async => const Success('p1'));
    when(() => watchPayment('p1')).thenAnswer((_) => payment.stream);
  });
  tearDown(() => unawaited(payment.close()));

  RechargeBloc build() => RechargeBloc(readOptions, pay, watchPayment);
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  blocTest<RechargeBloc, RechargeState>(
    'montant et opérateur choisis, paiement confirmé',
    build: build,
    act: (b) async {
      b.add(const RechargeStarted());
      await settle();
      b
        ..add(const RechargeAmountChanged(5000))
        ..add(const RechargeMethodSelected('wave'))
        ..add(const RechargeSubmitted());
      await settle();
      payment
        ..add(PaymentStatus.pending)
        ..add(PaymentStatus.succeeded);
      await settle();
    },
    skip: 4,
    expect: () => [
      filled.copyWith(status: RechargeStatus.starting),
      filled.copyWith(status: RechargeStatus.waiting),
      filled.copyWith(status: RechargeStatus.succeeded),
    ],
    verify: (_) => verify(() => pay(params)).called(1),
  );

  blocTest<RechargeBloc, RechargeState>(
    'montant hors limites ou opérateur absent : rien ne part',
    build: build,
    seed: () => filled,
    act: (b) => b
      ..add(const RechargeAmountChanged(499))
      ..add(const RechargeSubmitted())
      ..add(const RechargeAmountChanged(null))
      ..add(const RechargeSubmitted()),
    verify: (_) => verifyNever(() => pay(any())),
  );

  blocTest<RechargeBloc, RechargeState>(
    'pendant la création du paiement, le formulaire est figé : un seul paiement part',
    build: () {
      final created = Completer<Result<String>>();
      when(() => pay(any())).thenAnswer((_) => created.future);
      addTearDown(() => created.complete(const Success('p1')));
      return build();
    },
    seed: () => filled,
    act: (b) async {
      b.add(const RechargeSubmitted());
      await settle();
      b
        ..add(const RechargeAmountChanged(10000))
        ..add(const RechargeMethodSelected('orange'))
        ..add(const RechargeSubmitted());
      await settle();
    },
    verify: (b) {
      expect(b.state.status, RechargeStatus.starting);
      expect(b.state.amount, 5000);
      expect(b.state.methodId, 'wave');
      verify(() => pay(any())).called(1);
    },
  );

  blocTest<RechargeBloc, RechargeState>(
    'suivi terminé sans réponse de l’opérateur : l’attente s’arrête',
    build: build,
    seed: () => filled,
    act: (b) async {
      b.add(const RechargeSubmitted());
      await settle();
      payment.add(PaymentStatus.pending);
      await payment.close();
      await settle();
    },
    verify: (b) => expect(b.state.status, RechargeStatus.unconfirmed),
  );

  blocTest<RechargeBloc, RechargeState>(
    'paiement refusé : le livreur peut réessayer',
    build: build,
    seed: () => filled,
    act: (b) async {
      b.add(const RechargeSubmitted());
      await settle();
      payment.add(PaymentStatus.failed);
      await settle();
    },
    verify: (b) {
      expect(b.state.status, RechargeStatus.declined);
      expect(b.state.canPay, isTrue);
    },
  );

  blocTest<RechargeBloc, RechargeState>(
    'attente abandonnée : un échec est ignoré, une réussite est annoncée',
    build: build,
    seed: () => filled,
    act: (b) async {
      b.add(const RechargeSubmitted());
      await settle();
      b.add(const RechargeAbandoned());
      await settle();
      payment.add(PaymentStatus.failed);
      await settle();
      expect(b.state.status, RechargeStatus.editing);
      payment.add(PaymentStatus.succeeded);
      await settle();
    },
    verify: (b) => expect(b.state.status, RechargeStatus.succeeded),
  );

  blocTest<RechargeBloc, RechargeState>(
    'panneau rouvert pendant un paiement : il est toujours attendu',
    build: build,
    seed: () => filled.copyWith(status: RechargeStatus.waiting),
    act: (b) => b.add(const RechargeStarted()),
    expect: () => <RechargeState>[],
  );

  blocTest<RechargeBloc, RechargeState>(
    'paiement indisponible : la Failure est exposée',
    build: () {
      when(
        () => pay(any()),
      ).thenAnswer((_) async => const ErrorResult(ServerFailure()));
      return build();
    },
    seed: () => filled,
    act: (b) => b.add(const RechargeSubmitted()),
    expect: () => [
      filled.copyWith(status: RechargeStatus.starting),
      filled.copyWith(
        status: RechargeStatus.failure,
        failure: const ServerFailure(),
      ),
    ],
  );
}
