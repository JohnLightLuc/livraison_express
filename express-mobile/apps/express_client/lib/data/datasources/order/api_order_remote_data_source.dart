import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../mappers/polyline_decoder.dart';
import '../../models/order/geo_point_model.dart';
import '../../models/order/place_model.dart';
import '../../models/order/place_suggestion_model.dart';
import '../../models/order/placed_order_model.dart';
import '../../models/order/quote_mode_model.dart';
import '../../models/order/quote_model.dart';
import '../../models/order/text_match_model.dart';
import '../auth/network_exception.dart';
import 'active_order_limit_exception.dart';
import 'order_remote_data_source.dart';

/// Lieux, devis et commande auprès du serveur Express (API v1).
///
/// La clé Google reste sur le serveur : l'application ne parle qu'à l'API.
/// Un jeton de session lie la saisie et le choix d'un lieu (une seule session facturée).
class ApiOrderRemoteDataSource implements OrderRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiOrderRemoteDataSource(this._dio);

  static const String _vehicle = 'moto';
  static const String _standardMode = 'standard';
  static const int _tokenLength = 24;
  static const String _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  final Dio _dio;
  final math.Random _random = math.Random.secure();
  String? _session;

  @override
  Future<List<PlaceSuggestionModel>> searchPlaces(
    String query, {
    GeoPointModel? origin,
  }) async {
    final data = await _get('client/places', {
      'q': query,
      if (origin != null) 'lat': origin.latitude,
      if (origin != null) 'lng': origin.longitude,
      'session': _sessionToken(),
    });
    return [
      for (final item in data['data'] as List<dynamic>)
        _suggestion(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<PlaceModel> resolvePlace(String id) async {
    final data = await _get('client/places/$id', {'session': _sessionToken()});
    _session = null;
    final place = data['data'] as Map<String, dynamic>;
    return PlaceModel(
      id: '${place['id']}',
      name: place['name'] as String? ?? '',
      area: place['area'] as String? ?? '',
      latitude: (place['lat'] as num).toDouble(),
      longitude: (place['lng'] as num).toDouble(),
    );
  }

  @override
  Future<QuoteModel> quote({
    required PlaceModel pickup,
    required PlaceModel dropoff,
  }) async {
    final data = await _send(
      () => _dio.post<Map<String, dynamic>>(
        'client/quotes',
        data: {
          'pickup': {'lat': pickup.latitude, 'lng': pickup.longitude},
          'dropoff': {'lat': dropoff.latitude, 'lng': dropoff.longitude},
          'vehicle': _vehicle,
        },
      ),
    );
    final quote = data['data'] as Map<String, dynamic>;
    final modes = [
      for (final m in quote['modes'] as List<dynamic>)
        QuoteModeModel(
          key: (m as Map<String, dynamic>)['key'] as String,
          price: (m['price'] as num).toInt(),
          min: (m['min'] as num).toInt(),
          max: (m['max'] as num).toInt(),
        ),
    ];
    final standard = modes.firstWhere(
      (m) => m.key == _standardMode,
      orElse: () => modes.first,
    );
    final polyline = quote['polyline'] as String?;
    return QuoteModel(
      id: '${quote['id']}',
      distanceKm: (quote['distance_m'] as num) / 1000,
      durationMinutes: ((quote['duration_s'] as num) / 60).ceil(),
      standardPrice: standard.price,
      modes: modes,
      path: polyline == null || polyline.isEmpty
          ? const []
          : PolylineDecoder.decode(polyline),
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
    final data = await _send(
      () => _dio.post<Map<String, dynamic>>(
        'client/deliveries',
        data: {
          'quote_id': quoteId,
          'mode': modeCode,
          'price': price,
          'pickup_address': pickupAddress,
          'dropoff_address': dropoffAddress,
          'recipient_phone': recipientPhone,
          'needs_insulated_bag': needsInsulatedBag,
        },
      ),
    );
    final delivery = data['data'] as Map<String, dynamic>;
    return PlacedOrderModel(
      id: '${delivery['id']}',
      price: (delivery['proposed_price'] as num?)?.toInt() ?? price,
      modeCode: delivery['mode'] as String? ?? modeCode,
    );
  }

  PlaceSuggestionModel _suggestion(Map<String, dynamic> p) =>
      PlaceSuggestionModel(
        id: '${p['id']}',
        title: p['title'] as String? ?? '',
        subtitle: p['subtitle'] as String? ?? '',
        distanceMeters: (p['distance_m'] as num?)?.round(),
        kindCode: p['kind'] as String? ?? 'place',
        matches: [
          for (final m in (p['matches'] as List<dynamic>? ?? const []))
            TextMatchModel(
              offset: ((m as Map<String, dynamic>)['offset'] as num).toInt(),
              length: (m['length'] as num).toInt(),
            ),
        ],
      );

  String _sessionToken() => _session ??= String.fromCharCodes(
    List.generate(
      _tokenLength,
      (_) => _alphabet.codeUnitAt(_random.nextInt(_alphabet.length)),
    ),
  );

  Future<Map<String, dynamic>> _get(String path, Map<String, dynamic> query) =>
      _send(() => _dio.get<Map<String, dynamic>>(path, queryParameters: query));

  Future<Map<String, dynamic>> _send(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      return (await request()).data ?? const {};
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      final body = e.response?.data;
      if (body is Map && body['code'] == 'too_many_active_orders') {
        throw const ActiveOrderLimitException();
      }
      rethrow;
    }
  }
}
