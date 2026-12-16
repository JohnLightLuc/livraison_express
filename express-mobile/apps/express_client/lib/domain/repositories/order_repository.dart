import 'package:core/core.dart';

import '../entities/order/geo_point.dart';
import '../entities/order/order_draft.dart';
import '../entities/order/place.dart';
import '../entities/order/place_suggestion.dart';
import '../entities/order/placed_order.dart';
import '../entities/order/route_quote.dart';

/// Commande d'une course : lieux, estimation, envoi.
abstract interface class OrderRepository {
  /// Lieux correspondant à [query] (lieux populaires si vide) ; [origin] sert à
  /// calculer la distance affichée à côté de chaque résultat.
  Future<Result<List<PlaceSuggestion>>> searchPlaces(
    String query, {
    GeoPoint? origin,
  });

  /// Position actuelle de l'utilisateur, ou `null` si elle est indisponible
  /// (autorisation refusée, GPS coupé).
  Future<Result<Place?>> currentPlace();

  /// Localise un lieu proposé.
  Future<Result<Place>> resolvePlace(PlaceSuggestion suggestion);

  /// Estime le trajet entre [pickup] et [dropoff].
  Future<Result<RouteQuote>> quote({
    required Place pickup,
    required Place dropoff,
  });

  /// Enregistre la commande.
  Future<Result<PlacedOrder>> placeOrder(OrderDraft draft);
}
