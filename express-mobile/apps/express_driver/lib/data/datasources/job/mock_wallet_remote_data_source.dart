import 'package:injectable/injectable.dart';

import '../../models/job/wallet_model.dart';
import 'insufficient_credit_exception.dart';
import 'mock_driver_store.dart';
import 'wallet_remote_data_source.dart';

/// Simulacre du crédit prépayé du livreur.
@lazySingleton
class MockWalletRemoteDataSource implements WalletRemoteDataSource {
  /// Crée le simulacre.
  const MockWalletRemoteDataSource(this._store);

  final MockDriverStore _store;

  @override
  Stream<WalletModel> watchWallet() => _store.watch();

  @override
  Future<void> ensureCredit() async {
    if (!_store.hasCredit) throw const InsufficientCreditException();
  }
}
