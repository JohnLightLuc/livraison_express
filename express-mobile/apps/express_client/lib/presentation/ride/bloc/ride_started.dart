part of 'ride_event.dart';

/// La course est lancée : écoute des offres.
final class RideStarted extends RideEvent {
  /// Crée l'événement.
  const RideStarted({
    required this.orderId,
    required this.path,
    required this.price,
  });

  /// Valeur de orderId.
  final String orderId;

  /// Valeur de path.
  final List<GeoPoint> path;

  /// Valeur de price.
  final int price;

  @override
  List<Object?> get props => [orderId, path, price];
}
