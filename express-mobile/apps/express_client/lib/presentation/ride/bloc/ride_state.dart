import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/order/geo_point.dart';
import '../../../domain/entities/order/place.dart';
import '../../../domain/entities/ride/driver_offer.dart';
import '../../../domain/entities/ride/tracking_snapshot.dart';
import 'ride_status.dart';

/// État d'une course : offres reçues puis suivi du livreur.
final class RideState extends Equatable {
  /// Crée un état.
  const RideState({
    this.status = RideStatus.searching,
    this.orderId = '',
    this.path = const [],
    this.price = 0,
    this.offers = const [],
    this.acceptedOffer,
    this.snapshot,
    this.failure,
    this.driverRating = 0,
    this.isRating = false,
    this.pickup,
    this.dropoff,
  });

  /// Phase courante.
  final RideStatus status;

  /// Commande suivie.
  final String orderId;

  /// Tracé du trajet de livraison.
  final List<GeoPoint> path;

  /// Prix proposé par le client, en FCFA.
  final int price;

  /// Offres reçues.
  final List<DriverOffer> offers;

  /// Offre acceptée.
  final DriverOffer? acceptedOffer;

  /// Dernier instantané de suivi.
  final TrackingSnapshot? snapshot;

  /// Échec du dernier appel.
  final Failure? failure;

  /// Note donnée au livreur après la livraison (0 : pas encore choisie).
  final int driverRating;

  /// Vrai pendant l'envoi de la note.
  final bool isRating;

  /// Lieu de retrait.
  final Place? pickup;

  /// Lieu de livraison.
  final Place? dropoff;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  RideState copyWith({
    RideStatus? status,
    String? orderId,
    List<GeoPoint>? path,
    int? price,
    List<DriverOffer>? offers,
    DriverOffer? acceptedOffer,
    TrackingSnapshot? snapshot,
    Failure? failure,
    int? driverRating,
    bool? isRating,
    Place? pickup,
    Place? dropoff,
  }) => RideState(
    status: status ?? this.status,
    orderId: orderId ?? this.orderId,
    path: path ?? this.path,
    price: price ?? this.price,
    offers: offers ?? this.offers,
    acceptedOffer: acceptedOffer ?? this.acceptedOffer,
    snapshot: snapshot ?? this.snapshot,
    failure: failure,
    driverRating: driverRating ?? this.driverRating,
    isRating: isRating ?? this.isRating,
    pickup: pickup ?? this.pickup,
    dropoff: dropoff ?? this.dropoff,
  );

  @override
  List<Object?> get props => [
    status,
    orderId,
    path,
    price,
    offers,
    acceptedOffer,
    snapshot,
    failure,
    driverRating,
    isRating,
    pickup,
    dropoff,
  ];
}
