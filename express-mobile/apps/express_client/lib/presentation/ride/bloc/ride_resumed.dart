part of 'ride_event.dart';

/// Une course est rouverte (historique, accueil) : on la relit puis on la suit.
final class RideResumed extends RideEvent {
  /// Crée l'événement.
  const RideResumed(this.orderId);

  /// Commande à reprendre.
  final String orderId;

  @override
  List<Object?> get props => [orderId];
}
