part of 'order_event.dart';

/// Un lieu proposé a été choisi pour le champ actif.
final class OrderPlaceSelected extends OrderEvent {
  /// Crée l'événement.
  const OrderPlaceSelected(this.place);

  /// Valeur de place.
  final PlaceSuggestion place;

  @override
  List<Object?> get props => [place];
}
