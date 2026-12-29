import '../../models/order/geo_point_model.dart';
import '../../models/ride/driver_offer_model.dart';
import '../../models/ride/open_ride_model.dart';
import '../../models/ride/tracking_model.dart';

/// Appels distants des offres et du suivi d'une course.
abstract interface class RideRemoteDataSource {
  /// Offres reçues pour [orderId] (liste complète à chaque nouvelle offre).
  Stream<List<DriverOfferModel>> watchOffers({
    required String orderId,
    required int price,
  });

  /// Accepte l'offre [offerId].
  Future<void> acceptOffer({required String orderId, required String offerId});

  /// Suit la course le long de [path].
  Stream<TrackingModel> watchTracking({
    required String orderId,
    required List<GeoPointModel> path,
  });

  /// Relit la course [orderId].
  Future<OpenRideModel> open(String orderId);

  /// Annule la course.
  Future<void> cancel(String orderId);

  /// Note le livreur de la course livrée [orderId], de 1 à 5.
  Future<void> rateDriver({required String orderId, required int score});
}
