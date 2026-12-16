part of 'order_event.dart';

/// Le prix proposé monte (+1) ou descend (-1) d'un pas.
final class OrderPriceStepped extends OrderEvent {
  /// Crée l'événement.
  const OrderPriceStepped(this.steps);

  /// Valeur de steps.
  final int steps;

  @override
  List<Object?> get props => [steps];
}
