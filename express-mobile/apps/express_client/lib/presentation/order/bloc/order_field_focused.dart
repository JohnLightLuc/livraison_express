part of 'order_event.dart';

/// Un champ d'adresse prend le focus.
final class OrderFieldFocused extends OrderEvent {
  /// Crée l'événement.
  const OrderFieldFocused(this.field);

  /// Champ concerné.
  final OrderField field;

  @override
  List<Object?> get props => [field];
}
