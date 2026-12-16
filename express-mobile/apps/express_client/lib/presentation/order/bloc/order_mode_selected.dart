part of 'order_event.dart';

/// Le mode de livraison a changé.
final class OrderModeSelected extends OrderEvent {
  /// Crée l'événement.
  const OrderModeSelected(this.mode);

  /// Valeur de mode.
  final DeliveryMode mode;

  @override
  List<Object?> get props => [mode];
}
