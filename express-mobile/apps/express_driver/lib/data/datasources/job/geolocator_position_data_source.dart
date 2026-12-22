import 'dart:async';

import 'package:geolocator/geolocator.dart' hide PermissionDeniedException;

import '../../models/job/geo_point_model.dart';
import '../auth/permission_denied_exception.dart';
import 'position_data_source.dart';

/// Position GPS via le plugin `geolocator`.
class GeolocatorPositionDataSource implements PositionDataSource {
  /// Crée la source.
  const GeolocatorPositionDataSource();

  static const Duration _fixTimeout = Duration(seconds: 10);

  @override
  Future<GeoPointModel> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const PermissionDeniedException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException();
    }
    final position = await _fresh() ?? await Geolocator.getLastKnownPosition();
    if (position == null) {
      throw const PermissionDeniedException();
    }
    return GeoPointModel(position.latitude, position.longitude);
  }

  /// Position mesurée maintenant ; la dernière connue peut dater de plusieurs
  /// kilomètres. `null` si le GPS ne répond pas à temps.
  Future<Position?> _fresh() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _fixTimeout,
        ),
      );
    } on TimeoutException {
      return null;
    }
  }
}
