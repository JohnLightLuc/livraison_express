import 'package:injectable/injectable.dart';

import '../../entities/recharge/payment_status.dart';
import '../../repositories/recharge_repository.dart';

/// Suit un paiement jusqu'à son résultat.
@injectable
class WatchPaymentUseCase {
  /// Crée le cas d'usage.
  const WatchPaymentUseCase(this._repository);

  final RechargeRepository _repository;

  /// États successifs du paiement [paymentId].
  Stream<PaymentStatus> call(String paymentId) =>
      _repository.watchPayment(paymentId);
}
