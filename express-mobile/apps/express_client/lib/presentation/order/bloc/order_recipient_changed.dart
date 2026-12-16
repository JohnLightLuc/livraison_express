part of 'order_event.dart';

/// Le numéro du destinataire a changé.
final class OrderRecipientChanged extends OrderEvent {
  /// Crée l'événement.
  const OrderRecipientChanged(this.value);

  /// Valeur de value.
  final String value;

  @override
  List<Object?> get props => [value];
}
