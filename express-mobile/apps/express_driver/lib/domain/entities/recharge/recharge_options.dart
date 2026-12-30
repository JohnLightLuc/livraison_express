import 'package:equatable/equatable.dart';

import 'deposit_number.dart';
import 'online_recharge.dart';

/// Moyens de recharger le crédit.
final class RechargeOptions extends Equatable {
  /// Crée les moyens de recharge.
  const RechargeOptions({required this.depositNumbers, this.online});

  /// Numéros sur lesquels déposer avant d'appeler Express.
  final List<DepositNumber> depositNumbers;

  /// Paiement dans l'application ; `null` s'il est désactivé.
  final OnlineRecharge? online;

  @override
  List<Object?> get props => [depositNumbers, online];
}
