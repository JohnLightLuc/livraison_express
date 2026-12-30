import 'package:injectable/injectable.dart';

import '../../models/payment/payment_model.dart';
import '../job/mock_driver_store.dart';
import 'payment_remote_data_source.dart';

/// Paiement fictif, sans serveur : réussit après un court délai.
@lazySingleton
class MockPaymentRemoteDataSource implements PaymentRemoteDataSource {
  /// Crée le simulacre.
  MockPaymentRemoteDataSource(this._store);

  static const Duration _delay = Duration(seconds: 2);

  final MockDriverStore _store;
  final Map<String, int> _amounts = {};

  @override
  Future<PaymentModel> create({
    required int amount,
    required String methodId,
  }) async {
    final id = 'p${_amounts.length}';
    _amounts[id] = amount;
    return PaymentModel(id: id, status: 'pending');
  }

  @override
  Stream<PaymentModel> watch(String id) async* {
    await Future<void>.delayed(_delay);
    _store.recharge(_amounts[id]!);
    yield PaymentModel(id: id, status: 'succeeded');
  }
}
