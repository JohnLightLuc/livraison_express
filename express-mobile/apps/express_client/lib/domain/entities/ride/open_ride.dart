import 'package:equatable/equatable.dart';

import '../order/geo_point.dart';
import '../order/place.dart';
import 'driver_offer.dart';
import 'open_ride_stage.dart';

/// Course relue sur le serveur pour être reprise (recherche ou suivi).
final class OpenRide extends Equatable {
  /// Crée la course.
  const OpenRide({
    required this.orderId,
    required this.stage,
    required this.pickup,
    required this.dropoff,
    required this.path,
    required this.price,
    this.driver,
  });

  /// Identifiant de la commande.
  final String orderId;

  /// Étape atteinte.
  final OpenRideStage stage;

  /// Lieu de retrait.
  final Place pickup;

  /// Lieu de livraison.
  final Place dropoff;

  /// Tracé du trajet.
  final List<GeoPoint> path;

  /// Prix convenu, ou proposé tant qu'aucun livreur n'est choisi.
  final int price;

  /// Livreur choisi, le cas échéant.
  final DriverOffer? driver;

  @override
  List<Object?> get props => [
    orderId,
    stage,
    pickup,
    dropoff,
    path,
    price,
    driver,
  ];
}
