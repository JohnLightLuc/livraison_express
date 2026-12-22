import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/order/place_suggestion_model.dart';
import '../../models/order/placed_order_model.dart';
import '../../models/order/quote_model.dart';

/// Appels distants de la commande d'une course.
abstract interface class OrderRemoteDataSource {
  /// Lieux correspondant à [query] (lieux populaires si vide) ; [origin] sert
  /// aux distances.
  Future<List<PlaceSuggestionModel>> searchPlaces(
    String query, {
    GeoPointModel? origin,
  });

  /// Localise le lieu d'identifiant [id].
  Future<PlaceModel> resolvePlace(String id);

  /// Estime le trajet entre deux lieux.
  Future<QuoteModel> quote({
    required PlaceModel pickup,
    required PlaceModel dropoff,
  });

  /// Enregistre la commande.
  Future<PlacedOrderModel> placeOrder({
    required String quoteId,
    required String pickupAddress,
    required String dropoffAddress,
    required String modeCode,
    required bool needsInsulatedBag,
    required String recipientPhone,
    required int price,
  });
}
