import 'package:dio/dio.dart';

import '../../mappers/polyline_decoder.dart';
import '../../models/order/place_model.dart';
import '../../models/order/place_suggestion_model.dart';
import '../../models/order/placed_order_model.dart';
import '../../models/order/quote_model.dart';
import '../auth/network_exception.dart';
import 'mock_order_remote_data_source.dart';
import 'order_remote_data_source.dart';
import 'popular_places.dart';
import 'standard_price.dart';

/// Lieux, adresses et itinéraires via les API Google (Places, Directions).
///
/// Le backend Express n'existe pas encore : l'enregistrement de la commande et
/// le repli (itinéraire indisponible) restent simulés par [MockOrderRemoteDataSource].
class GoogleOrderRemoteDataSource implements OrderRemoteDataSource {
  /// Crée la source ; [apiKey] est la clé Google Maps.
  GoogleOrderRemoteDataSource(this._dio, this._apiKey, this._fallback);

  final Dio _dio;
  final String _apiKey;
  final MockOrderRemoteDataSource _fallback;

  static const String _places = 'https://maps.googleapis.com/maps/api/place';
  static const String _directions =
      'https://maps.googleapis.com/maps/api/directions/json';
  static const String _abidjanBias = '5.345,-4.024';
  static const int _biasRadiusMeters = 40000;

  @override
  Future<List<PlaceSuggestionModel>> searchPlaces(String query) async {
    final input = query.trim();
    if (input.isEmpty) return _fallback.searchPlaces('');
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_places/autocomplete/json',
        queryParameters: {
          'input': input,
          'language': 'fr',
          'components': 'country:ci',
          'location': _abidjanBias,
          'radius': _biasRadiusMeters,
          'key': _apiKey,
        },
      );
      final predictions = res.data?['predictions'] as List? ?? const [];
      return [
        for (final p in predictions)
          if (p is Map && p['place_id'] is String)
            PlaceSuggestionModel(
              id: p['place_id'] as String,
              title:
                  _text(p['structured_formatting'], 'main_text') ??
                  (p['description'] as String? ?? ''),
              subtitle:
                  _text(p['structured_formatting'], 'secondary_text') ?? '',
            ),
      ];
    } on DioException {
      throw const NetworkException();
    }
  }

  @override
  Future<PlaceModel> resolvePlace(String id) async {
    if (id.startsWith(PopularPlaces.idPrefix)) {
      return _fallback.resolvePlace(id);
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_places/details/json',
        queryParameters: {
          'place_id': id,
          'language': 'fr',
          'fields': 'name,formatted_address,vicinity,geometry/location',
          'key': _apiKey,
        },
      );
      final result = res.data?['result'];
      final location = result is Map && result['geometry'] is Map
          ? (result['geometry'] as Map)['location']
          : null;
      if (result is! Map || location is! Map) {
        throw StateError('Lieu introuvable');
      }
      return PlaceModel(
        id: id,
        name: (result['name'] ?? '').toString(),
        area: (result['vicinity'] ?? result['formatted_address'] ?? '')
            .toString(),
        latitude: (location['lat'] as num).toDouble(),
        longitude: (location['lng'] as num).toDouble(),
      );
    } on DioException {
      throw const NetworkException();
    }
  }

  @override
  Future<QuoteModel> quote({
    required PlaceModel pickup,
    required PlaceModel dropoff,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _directions,
        queryParameters: {
          'origin': '${pickup.latitude},${pickup.longitude}',
          'destination': '${dropoff.latitude},${dropoff.longitude}',
          'mode': 'driving',
          'key': _apiKey,
        },
      );
      final route = (res.data?['routes'] as List?)?.firstOrNull;
      final leg = route is Map ? (route['legs'] as List?)?.firstOrNull : null;
      if (route is! Map || leg is! Map) {
        return _fallback.estimate(pickup, dropoff);
      }
      final km = ((leg['distance'] as Map)['value'] as num) / 1000;
      final seconds = (leg['duration'] as Map)['value'] as num;
      final encoded = (route['overview_polyline'] as Map)['points'] as String;
      return QuoteModel(
        distanceKm: (km * 10).round() / 10,
        durationMinutes: (seconds / 60).round(),
        standardPrice: StandardPrice.priceFor(km.toDouble()),
        path: PolylineDecoder.decode(encoded),
      );
    } on DioException {
      return _fallback.estimate(pickup, dropoff);
    }
  }

  @override
  Future<PlacedOrderModel> placeOrder({
    required String pickupId,
    required String dropoffId,
    required String modeCode,
    required bool needsInsulatedBag,
    required String recipientPhone,
    required int price,
  }) => _fallback.placeOrder(
    pickupId: pickupId,
    dropoffId: dropoffId,
    modeCode: modeCode,
    needsInsulatedBag: needsInsulatedBag,
    recipientPhone: recipientPhone,
    price: price,
  );

  String? _text(Object? map, String key) =>
      map is Map ? map[key] as String? : null;
}
