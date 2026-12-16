part of 'wallet_event.dart';

/// Le livreur recharge son crédit.
final class WalletRechargeRequested extends WalletEvent {
  /// Crée l'événement.
  const WalletRechargeRequested(this.amount);

  /// Montant, en FCFA.
  final int amount;

  @override
  List<Object?> get props => [amount];
}
