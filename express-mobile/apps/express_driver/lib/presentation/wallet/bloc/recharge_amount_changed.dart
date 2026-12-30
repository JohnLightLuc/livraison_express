part of 'recharge_event.dart';

/// Montant saisi ou choisi.
final class RechargeAmountChanged extends RechargeEvent {
  /// Crée l'événement.
  const RechargeAmountChanged(this.amount);

  /// Montant en FCFA ; `null` si le champ est vide.
  final int? amount;

  @override
  List<Object?> get props => [amount];
}
