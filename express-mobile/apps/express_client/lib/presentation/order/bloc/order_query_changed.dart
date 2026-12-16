part of 'order_event.dart';

/// Le texte d'un champ d'adresse a changé.
final class OrderQueryChanged extends OrderEvent {
  /// Crée l'événement.
  const OrderQueryChanged({required this.field, required this.text});

  /// Valeur de field.
  final OrderField field;

  /// Valeur de text.
  final String text;

  @override
  List<Object?> get props => [field, text];
}
