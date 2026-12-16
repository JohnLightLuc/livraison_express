import 'dart:async';

import 'package:core/core.dart';
import 'package:express_driver/data/datasources/job/insufficient_credit_exception.dart';
import 'package:express_driver/data/datasources/job/mock_dispatch_remote_data_source.dart';
import 'package:express_driver/data/datasources/job/mock_driver_store.dart';
import 'package:express_driver/data/datasources/job/mock_wallet_remote_data_source.dart';
import 'package:express_driver/data/repositories/wallet_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'la livraison déduit 10 % de frais du crédit et crédite le gain net',
    () async {
      final store = MockDriverStore();
      final dispatch = MockDispatchRemoteDataSource(store);
      await dispatch.accept(requestId: 'job-1', price: 2000);
      final first = await dispatch.advance('job-1');
      final last = await dispatch.advance('job-1');
      expect(first.stageCode, 'to_dropoff');
      expect(last.stageCode, 'delivered');
      expect(last.cashCollected, 2000);
      expect(last.commission, 200);
      expect(store.current.balance, 4800);
      expect(store.current.todayEarnings, 1800);
      expect(store.current.todayDeliveries, 1);
    },
  );

  test(
    'crédit sous le minimum : ensureCredit échoue en InsufficientCreditFailure',
    () async {
      final store = MockDriverStore()..settle(cash: 0, commission: 4600);
      final repo = WalletRepositoryImpl(MockWalletRemoteDataSource(store));
      expect(
        await repo.ensureCredit(),
        const ErrorResult<void>(InsufficientCreditFailure()),
      );
      expect(
        () => MockWalletRemoteDataSource(store).ensureCredit(),
        throwsA(isA<InsufficientCreditException>()),
      );
    },
  );

  test('la recharge remonte dans le flux du portefeuille', () async {
    final store = MockDriverStore();
    final repo = WalletRepositoryImpl(MockWalletRemoteDataSource(store));
    final seen = <Result<dynamic>>[];
    final sub = repo.watchWallet().listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    store.recharge(1000);
    await Future<void>.delayed(Duration.zero);
    unawaited(sub.cancel());
    expect(seen, hasLength(2));
    expect(store.current.balance, 6000);
  });
}
