import 'package:injectable/injectable.dart';

import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/order/place_suggestion_model.dart';
import '../../models/order/placed_order_model.dart';
import '../../models/order/quote_model.dart';
import '../../models/order/text_match_model.dart';
import '../auth/mock_latency.dart';
import 'order_remote_data_source.dart';
import 'popular_places.dart';
import 'standard_price.dart';

/// Simulacre du serveur de commande (le backend n'est pas opérationnel).
///
/// Sert aussi de repli à la source Google : lieux populaires, tracé en ligne
/// droite et enregistrement de la commande.
@lazySingleton
class MockOrderRemoteDataSource implements OrderRemoteDataSource {
  @override
  Future<List<PlaceSuggestionModel>> searchPlaces(
    String query, {
    GeoPointModel? origin,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) await Future<void>.delayed(kMockLatency ~/ 3);
    return [
      for (final p in PopularPlaces.all)
        if (q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.area.toLowerCase().contains(q))
          PlaceSuggestionModel(
            id: p.id,
            title: p.name,
            subtitle: p.area,
            kindCode: 'area',
            distanceMeters: origin == null
                ? null
                : StandardPrice.straightMeters(
                    origin.latitude,
                    origin.longitude,
                    p.latitude,
                    p.longitude,
                  ),
            matches: _matches(p.name, q),
          ),
    ];
  }

  List<TextMatchModel> _matches(String title, String query) {
    if (query.isEmpty) return const [];
    final at = title.toLowerCase().indexOf(query);
    return at < 0
        ? const []
        : [TextMatchModel(offset: at, length: query.length)];
  }

  @override
  Future<PlaceModel> resolvePlace(String id) async {
    await Future<void>.delayed(kMockLatency ~/ 4);
    final place = PopularPlaces.byId(id);
    if (place == null) throw StateError('Lieu inconnu : $id');
    return place;
  }

  @override
  Future<QuoteModel> quote({
    required PlaceModel pickup,
    required PlaceModel dropoff,
  }) async {
    await Future<void>.delayed(kMockLatency);
    return estimate(pickup, dropoff);
  }

  /// Estimation locale, tracé en ligne droite.
  QuoteModel estimate(PlaceModel pickup, PlaceModel dropoff) {
    final km = StandardPrice.roadKm(pickup, dropoff);
    return QuoteModel(
      distanceKm: (km * 10).round() / 10,
      durationMinutes: StandardPrice.minutesFor(km),
      standardPrice: StandardPrice.priceFor(km),
      path: [
        GeoPointModel(pickup.latitude, pickup.longitude),
        GeoPointModel(dropoff.latitude, dropoff.longitude),
      ],
    );
  }

  @override
  Future<PlacedOrderModel> placeOrder({
    required String quoteId,
    required String pickupAddress,
    required String dropoffAddress,
    required String modeCode,
    required bool needsInsulatedBag,
    required String recipientPhone,
    required int price,
  }) async {
    await Future<void>.delayed(kMockLatency);
    return PlacedOrderModel(
      id: 'order-${DateTime.now().millisecondsSinceEpoch}',
      price: price,
      modeCode: modeCode,
    );
  }
}
