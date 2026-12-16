import 'package:core/core.dart';

import '../entities/order/order_draft.dart';
import '../entities/order/place.dart';
import '../entities/order/place_suggestion.dart';
import '../entities/order/placed_order.dart';
import '../entities/order/route_quote.dart';

/// Commande d'une course : lieux, estimation, envoi.
abstract interface class OrderRepository {
  /// Lieux correspondant à [query] (lieux populaires si vide).
  Future<Result<List<PlaceSuggestion>>> searchPlaces(String query);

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
