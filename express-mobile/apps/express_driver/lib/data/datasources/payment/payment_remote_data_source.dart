import '../../models/payment/payment_model.dart';

/// Recharges payées en ligne.
abstract interface class PaymentRemoteDataSource {
  /// Crée un paiement.
  Future<PaymentModel> create({required int amount, required String methodId});

  /// Relit le paiement [id] jusqu'à son résultat.
  Stream<PaymentModel> watch(String id);
}
