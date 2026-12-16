import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Découpe un tracé à une fraction de sa longueur (pour le dessiner progressivement).
abstract final class AppRouteTrim {
  /// Début de [points] couvrant [fraction] (0 à 1) de la longueur totale.
  static List<LatLng> partial(List<LatLng> points, double fraction) {
    if (points.length < 2 || fraction >= 1) return points;
    if (fraction <= 0) return [points.first];
    final lengths = <double>[
      for (var i = 1; i < points.length; i++)
        _distance(points[i - 1], points[i]),
    ];
    final target = lengths.fold<double>(0, (a, b) => a + b) * fraction;
    final result = <LatLng>[points.first];
    var walked = 0.0;
    for (var i = 0; i < lengths.length; i++) {
      if (walked + lengths[i] >= target) {
        final t = lengths[i] == 0 ? 0.0 : (target - walked) / lengths[i];
        final a = points[i];
        final b = points[i + 1];
        result.add(
          LatLng(
            a.latitude + (b.latitude - a.latitude) * t,
            a.longitude + (b.longitude - a.longitude) * t,
          ),
        );
        return result;
      }
      walked += lengths[i];
      result.add(points[i + 1]);
    }
    return result;
  }

  static double _distance(LatLng a, LatLng b) {
    final dLat = b.latitude - a.latitude;
    final dLng =
        (b.longitude - a.longitude) * math.cos(a.latitude * math.pi / 180);
    return math.sqrt(dLat * dLat + dLng * dLng);
  }
}
