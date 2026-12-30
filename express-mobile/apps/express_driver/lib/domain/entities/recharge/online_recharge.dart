import 'package:equatable/equatable.dart';

import 'payment_method.dart';

/// Conditions d'une recharge payée dans l'application.
final class OnlineRecharge extends Equatable {
  /// Crée les conditions.
  const OnlineRecharge({
    required this.minimum,
    required this.maximum,
    required this.methods,
  });

  /// Plus petit montant accepté, en FCFA.
  final int minimum;

  /// Plus grand montant accepté, en FCFA.
  final int maximum;

  /// Opérateurs disponibles.
  final List<PaymentMethod> methods;

  /// Vrai si [amount] peut être payé.
  bool accepts(int amount) => amount >= minimum && amount <= maximum;

  @override
  List<Object?> get props => [minimum, maximum, methods];
}
