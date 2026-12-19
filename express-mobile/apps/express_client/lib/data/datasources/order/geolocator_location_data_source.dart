import 'dart:async';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/order/place_model.dart';
import 'location_data_source.dart';

/// Position GPS (plugin `geolocator`), nommée par géocodage inverse Google si une clé est fournie.
///
/// Le résultat est gardé quelques minutes : ouvrir plusieurs commandes de suite
/// ne relance ni le GPS ni le géocodage.
class GeolocatorLocationDataSource implements LocationDataSource {
  /// Crée la source ; [apiKey] vide désactive le géocodage inverse.
  GeolocatorLocationDataSource(this._dio, this._apiKey);

  final Dio _dio;
  final String _apiKey;

  static const String currentId = 'current';
  static const String _geocodeUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';
  static const Duration _fixTimeout = Duration(seconds: 8);
  static const Duration _cacheLifetime = Duration(minutes: 5);
  static const int _nameParts = 2;

  PlaceModel? _cached;
  DateTime? _cachedAt;

  @override
  Future<PlaceModel?> currentPlace() async {
    final cachedAt = _cachedAt;
    if (_cached != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _cacheLifetime) {
      return _cached;
    }
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final position = await _fresh() ?? await Geolocator.getLastKnownPosition();
    if (position == null) {
      return null;
    }
    final place = PlaceModel(
      id: currentId,
      name: await _name(position.latitude, position.longitude),
      area: '',
      latitude: position.latitude,
      longitude: position.longitude,
    );
    _cached = place;
    _cachedAt = DateTime.now();
    return place;
  }

  Future<String> _name(double latitude, double longitude) async {
    if (_apiKey.isEmpty) return '';
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _geocodeUrl,
        queryParameters: {
          'latlng': '$latitude,$longitude',
          'language': 'fr',
          'result_type': 'street_address|route|neighborhood|sublocality',
          'key': _apiKey,
        },
      );
      final results = res.data?['results'] as List? ?? const [];
      final first = results.firstOrNull;
      final address = first is Map
          ? first['formatted_address'] as String?
          : null;
      if (address == null) return '';
      return address.split(',').take(_nameParts).join(',').trim();
    } on DioException {
      return '';
    }
  }

  /// Position mesurée maintenant ; la dernière connue peut dater de plusieurs
  /// kilomètres. `null` si le GPS ne répond pas à temps.
  Future<Position?> _fresh() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: _fixTimeout,
        ),
      );
    } on TimeoutException {
      return null;
    }
  }
}
