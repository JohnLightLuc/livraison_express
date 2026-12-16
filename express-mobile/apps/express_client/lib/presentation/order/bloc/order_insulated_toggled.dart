part of 'order_event.dart';

/// L'option sac isotherme a changé.
final class OrderInsulatedToggled extends OrderEvent {
  /// Crée l'événement.
  const OrderInsulatedToggled(this.value);

  /// Valeur de value.
  final bool value;

  @override
  List<Object?> get props => [value];
}
