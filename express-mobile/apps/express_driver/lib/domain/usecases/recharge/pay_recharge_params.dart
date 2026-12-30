import 'package:equatable/equatable.dart';

/// Montant et opérateur d'une recharge.
final class PayRechargeParams extends Equatable {
  /// Crée les paramètres.
  const PayRechargeParams({required this.amount, required this.methodId});

  /// Montant, en FCFA.
  final int amount;

  /// Identifiant de l'opérateur.
  final String methodId;

  @override
  List<Object?> get props => [amount, methodId];
}
