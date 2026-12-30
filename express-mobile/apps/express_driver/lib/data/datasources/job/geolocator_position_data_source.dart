import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart' hide PermissionDeniedException;

import '../../models/job/geo_point_model.dart';
import '../auth/permission_denied_exception.dart';
import 'position_data_source.dart';

/// Position GPS via le plugin `geolocator`.
///
/// Sur Android, tant que le livreur est en ligne, la position est suivie par un
/// service de premier plan (notification permanente) : elle reste à jour quand
/// l'application passe en arrière-plan, par exemple pendant la navigation.
class GeolocatorPositionDataSource implements PositionDataSource {
  /// Crée la source ; [noticeTitle] et [noticeText] forment la notification du suivi.
  GeolocatorPositionDataSource({
    required this.noticeTitle,
    required this.noticeText,
  });

  /// Titre de la notification permanente.
  final String noticeTitle;

  /// Texte de la notification permanente.
  final String noticeText;

  static const Duration _trackEvery = Duration(seconds: 5);
  static const Duration _maxAge = Duration(seconds: 30);

  StreamSubscription<Position>? _tracking;
  Position? _latest;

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
    _track();
    final latest = _latest;
    if (latest != null &&
        DateTime.now().difference(latest.timestamp) < _maxAge) {
      return GeoPointModel(latest.latitude, latest.longitude);
    }
    final position =
        await _fresh() ?? _latest ?? await Geolocator.getLastKnownPosition();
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

  @override
  Future<void> release() async {
    final tracking = _tracking;
    _tracking = null;
    _latest = null;
    await tracking?.cancel();
  }

  void _track() {
    if (_tracking != null || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _tracking =
        Geolocator.getPositionStream(
          locationSettings: AndroidSettings(
            intervalDuration: _trackEvery,
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: noticeTitle,
              notificationText: noticeText,
              notificationIcon: const AndroidResource(name: 'ic_stat_express'),
              enableWakeLock: true,
              setOngoing: true,
            ),
          ),
        ).listen(
          (position) => _latest = position,
          // Service refusé (permission retirée…) : on revient aux lectures ponctuelles.
          onError: (Object _) => unawaited(release()),
        );
  }
}
