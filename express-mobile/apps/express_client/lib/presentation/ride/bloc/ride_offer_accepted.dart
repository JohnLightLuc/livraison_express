part of 'ride_event.dart';

/// Le client accepte l'offre d'un livreur.
final class RideOfferAccepted extends RideEvent {
  /// Crée l'événement.
  const RideOfferAccepted(this.offer);

  /// Valeur de offer.
  final DriverOffer offer;

  @override
  List<Object?> get props => [offer];
}
