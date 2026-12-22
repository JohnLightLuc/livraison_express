import 'dart:collection';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../mappers/polyline_decoder.dart';
import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/order/place_suggestion_model.dart';
import '../../models/order/placed_order_model.dart';
import '../../models/order/quote_model.dart';
import '../../models/order/text_match_model.dart';
import '../auth/network_exception.dart';
import 'mock_order_remote_data_source.dart';
import 'order_remote_data_source.dart';
import 'popular_places.dart';
import 'search_cache_entry.dart';
import 'standard_price.dart';

/// Lieux, adresses et itinéraires via les API Google (Places, Directions).
///
/// Le backend Express n'existe pas encore : l'enregistrement de la commande et
/// le repli (itinéraire indisponible) restent simulés par [MockOrderRemoteDataSource].
///
/// La recherche limite les requêtes facturées : pas d'appel sous 3 caractères
/// (les lieux populaires locaux s'affichent), cache des résultats par requête
/// pendant 10 minutes, jeton de session partagé entre la saisie et le choix du
/// lieu (une seule session facturée), détails demandés uniquement à la
/// sélection, champs réduits au nécessaire.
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
  static const int minQueryLength = 3;
  static const Duration _cacheLifetime = Duration(minutes: 10);
  static const int _cacheSize = 40;
  static const int _originPrecision = 3;
  static const int _tokenLength = 24;

  final LinkedHashMap<String, SearchCacheEntry> _cache = LinkedHashMap();
  String? _sessionToken;

  @override
  Future<List<PlaceSuggestionModel>> searchPlaces(
    String query, {
    GeoPointModel? origin,
  }) async {
    final input = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (input.length < minQueryLength) {
      return _fallback.searchPlaces(input, origin: origin);
    }
    final key = _cacheKey(input, origin);
    final cached = _cache.remove(key);
    if (cached != null &&
        DateTime.now().difference(cached.at) < _cacheLifetime) {
      _cache[key] = cached;
      return cached.results;
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_places/autocomplete/json',
        queryParameters: {
          'input': input,
          'language': 'fr',
          'components': 'country:ci',
          'location': _abidjanBias,
          'radius': _biasRadiusMeters,
          if (origin != null)
            'origin': '${origin.latitude},${origin.longitude}',
          'sessiontoken': _session(),
          'key': _apiKey,
        },
      );
      final predictions = res.data?['predictions'] as List? ?? const [];
      final results = [
        for (final p in predictions)
          if (p is Map && p['place_id'] is String) _suggestion(p),
      ];
      _cache[key] = SearchCacheEntry(results, DateTime.now());
      if (_cache.length > _cacheSize) _cache.remove(_cache.keys.first);
      return results;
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
          'fields': 'name,vicinity,geometry/location',
          'sessiontoken': _session(),
          'key': _apiKey,
        },
      );
      // Le choix du lieu clôt la session de recherche : la suivante en ouvre une autre.
      _sessionToken = null;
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
        area: (result['vicinity'] ?? '').toString(),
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
    required String quoteId,
    required String pickupAddress,
    required String dropoffAddress,
    required String modeCode,
    required bool needsInsulatedBag,
    required String recipientPhone,
    required int price,
  }) => _fallback.placeOrder(
    quoteId: quoteId,
    pickupAddress: pickupAddress,
    dropoffAddress: dropoffAddress,
    modeCode: modeCode,
    needsInsulatedBag: needsInsulatedBag,
    recipientPhone: recipientPhone,
    price: price,
  );

  PlaceSuggestionModel _suggestion(Map<dynamic, dynamic> p) {
    final format = p['structured_formatting'];
    final main = format is Map ? format['main_text'] as String? : null;
    final secondary = format is Map
        ? format['secondary_text'] as String?
        : null;
    final matched = format is Map
        ? format['main_text_matched_substrings']
        : null;
    return PlaceSuggestionModel(
      id: p['place_id'] as String,
      title: main ?? (p['description'] as String? ?? ''),
      subtitle: secondary ?? '',
      distanceMeters: (p['distance_meters'] as num?)?.round(),
      matches: [
        if (matched is List)
          for (final m in matched)
            if (m is Map)
              TextMatchModel(
                offset: (m['offset'] as num?)?.toInt() ?? 0,
                length: (m['length'] as num?)?.toInt() ?? 0,
              ),
      ],
      kindCode: _kindOf((p['types'] as List?)?.cast<String>() ?? const []),
    );
  }

  String _kindOf(List<String> types) {
    bool any(Set<String> wanted) => types.any(wanted.contains);
    if (any(_shop)) return 'shop';
    if (any(_food)) return 'food';
    if (any(_health)) return 'health';
    if (any(_transport)) return 'transport';
    if (any(_area)) return 'area';
    return 'place';
  }

  static const Set<String> _shop = {
    'store',
    'supermarket',
    'shopping_mall',
    'grocery_or_supermarket',
    'clothing_store',
    'department_store',
    'convenience_store',
  };
  static const Set<String> _food = {
    'restaurant',
    'cafe',
    'bar',
    'meal_takeaway',
    'bakery',
    'night_club',
    'food',
  };
  static const Set<String> _health = {
    'pharmacy',
    'hospital',
    'doctor',
    'drugstore',
    'health',
  };
  static const Set<String> _transport = {
    'bus_station',
    'transit_station',
    'train_station',
    'airport',
    'taxi_stand',
  };
  static const Set<String> _area = {
    'route',
    'locality',
    'sublocality',
    'neighborhood',
    'political',
  };

  String _session() => _sessionToken ??= _newToken();

  String _newToken() {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = math.Random.secure();
    return List.generate(
      _tokenLength,
      (_) => alphabet[random.nextInt(alphabet.length)],
    ).join();
  }

  String _cacheKey(String input, GeoPointModel? origin) {
    final at = origin == null
        ? ''
        : '${origin.latitude.toStringAsFixed(_originPrecision)},'
              '${origin.longitude.toStringAsFixed(_originPrecision)}';
    return '${input.toLowerCase()}|$at';
  }
}
