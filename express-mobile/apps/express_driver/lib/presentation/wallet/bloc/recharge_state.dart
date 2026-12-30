import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/recharge/recharge_options.dart';
import 'recharge_status.dart';

/// État de la recharge du crédit.
final class RechargeState extends Equatable {
  /// Crée un état.
  const RechargeState({
    this.status = RechargeStatus.loading,
    this.options,
    this.amount,
    this.methodId,
    this.failure,
  });

  /// Phase courante.
  final RechargeStatus status;

  /// Moyens de recharge ; `null` tant qu'ils ne sont pas lus.
  final RechargeOptions? options;

  /// Montant saisi, en FCFA.
  final int? amount;

  /// Opérateur choisi.
  final String? methodId;

  /// Erreur technique.
  final Failure? failure;

  /// Vrai si le paiement peut être lancé.
  bool get canPay {
    final amount = this.amount;
    return amount != null &&
        methodId != null &&
        (options?.online?.accepts(amount) ?? false) &&
        status != RechargeStatus.starting &&
        status != RechargeStatus.waiting;
  }

  /// Vrai si le montant saisi est hors limites.
  bool get isAmountRefused {
    final amount = this.amount;
    return amount != null && !(options?.online?.accepts(amount) ?? true);
  }

  /// Copie avec une nouvelle phase ; [failure] retombe à `null` s'il n'est pas fourni.
  RechargeState copyWith({
    RechargeStatus? status,
    RechargeOptions? options,
    String? methodId,
    Failure? failure,
  }) => RechargeState(
    status: status ?? this.status,
    options: options ?? this.options,
    amount: amount,
    methodId: methodId ?? this.methodId,
    failure: failure,
  );

  /// Copie avec un montant, éventuellement effacé.
  RechargeState withAmount(int? amount) => RechargeState(
    status: RechargeStatus.editing,
    options: options,
    amount: amount,
    methodId: methodId,
  );

  @override
  List<Object?> get props => [status, options, amount, methodId, failure];
}
