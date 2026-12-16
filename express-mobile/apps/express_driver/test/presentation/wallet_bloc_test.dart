import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/job/wallet.dart';
import 'package:express_driver/domain/usecases/job/recharge_wallet_use_case.dart';
import 'package:express_driver/domain/usecases/job/watch_wallet_use_case.dart';
import 'package:express_driver/presentation/wallet/bloc/wallet_bloc.dart';
import 'package:express_driver/presentation/wallet/bloc/wallet_event.dart';
import 'package:express_driver/presentation/wallet/bloc/wallet_state.dart';
import 'package:express_driver/presentation/wallet/bloc/wallet_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchWallet extends Mock implements WatchWalletUseCase {}

class MockRecharge extends Mock implements RechargeWalletUseCase {}

const wallet = Wallet(
  balance: 5000,
  todayEarnings: 0,
  todayDeliveries: 0,
  transactions: [],
);
const wait = Duration(milliseconds: 30);

void main() {
  late MockWatchWallet watch;
  late MockRecharge recharge;
  late StreamController<Result<Wallet>> stream;

  setUp(() {
    watch = MockWatchWallet();
    recharge = MockRecharge();
    stream = StreamController<Result<Wallet>>();
    when(() => watch()).thenAnswer((_) => stream.stream);
  });
  tearDown(() => unawaited(stream.close()));

  blocTest<WalletBloc, WalletState>(
    'le portefeuille reçu passe l’écran à ready',
    build: () => WalletBloc(watch, recharge),
    act: (b) async {
      b.add(const WalletStarted());
      await Future<void>.delayed(Duration.zero);
      stream.add(const Success(wallet));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, WalletStatus.ready);
      expect(b.state.wallet?.balance, 5000);
    },
  );

  blocTest<WalletBloc, WalletState>(
    'recharge : le montant est transmis, puis retour à ready',
    build: () {
      when(() => recharge(any())).thenAnswer((_) async => const Success(null));
      return WalletBloc(watch, recharge);
    },
    act: (b) => b.add(const WalletRechargeRequested(2000)),
    wait: wait,
    verify: (b) {
      verify(() => recharge(2000)).called(1);
      expect(b.state.status, WalletStatus.ready);
    },
  );
}
