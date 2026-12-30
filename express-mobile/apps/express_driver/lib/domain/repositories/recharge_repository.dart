import 'package:core/core.dart';

import '../entities/recharge/payment_status.dart';
import '../entities/recharge/recharge_options.dart';

/// Recharge du crédit prépayé.
abstract interface class RechargeRepository {
  /// Moyens de recharge proposés par le serveur.
  Future<Result<RechargeOptions>> readOptions();

  /// Crée un paiement et ouvre sa page ; renvoie son identifiant.
  Future<Result<String>> pay({required int amount, required String methodId});

  /// État du paiement [paymentId], jusqu'à son résultat.
  Stream<PaymentStatus> watchPayment(String paymentId);
}
