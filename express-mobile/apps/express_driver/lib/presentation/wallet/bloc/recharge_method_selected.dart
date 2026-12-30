part of 'recharge_event.dart';

/// Opérateur choisi.
final class RechargeMethodSelected extends RechargeEvent {
  /// Crée l'événement.
  const RechargeMethodSelected(this.methodId);

  /// Identifiant de l'opérateur.
  final String methodId;

  @override
  List<Object?> get props => [methodId];
}
