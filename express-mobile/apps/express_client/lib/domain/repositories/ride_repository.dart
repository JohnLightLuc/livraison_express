import 'package:core/core.dart';

import '../entities/order/geo_point.dart';
import '../entities/ride/driver_offer.dart';
import '../entities/ride/open_ride.dart';
import '../entities/ride/tracking_snapshot.dart';

/// Offres des livreurs et suivi d'une course.
abstract interface class RideRepository {
  /// Offres reçues pour la commande [orderId] (liste complète à chaque nouvelle offre).
  Stream<Result<List<DriverOffer>>> watchOffers({
    required String orderId,
    required int price,
  });

  /// Accepte l'offre [offerId] ; la course démarre.
  Future<Result<void>> acceptOffer({
    required String orderId,
    required String offerId,
  });

  /// Suit la course le long de [path] jusqu'à la livraison.
  Stream<Result<TrackingSnapshot>> watchTracking({
    required String orderId,
    required List<GeoPoint> path,
  });

  /// Relit la course [orderId] pour la reprendre.
  Future<Result<OpenRide>> open(String orderId);

  /// Annule la course avant le retrait.
  Future<Result<void>> cancel(String orderId);

  /// Note le livreur de la course livrée [orderId], de 1 à 5.
  Future<Result<void>> rateDriver({
    required String orderId,
    required int score,
  });
}
