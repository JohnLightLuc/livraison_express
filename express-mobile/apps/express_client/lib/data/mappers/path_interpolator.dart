import 'dart:math' as math;

import '../models/order/geo_point_model.dart';

/// Position le long d'un tracé, pour simuler le déplacement d'un livreur.
abstract final class PathInterpolator {
  /// Point situé à la fraction [fraction] (0 à 1) de la longueur de [path].
  static GeoPointModel pointAt(List<GeoPointModel> path, double fraction) {
    if (path.length < 2 || fraction <= 0) return path.first;
    if (fraction >= 1) return path.last;
    final lengths = <double>[
      for (var i = 1; i < path.length; i++) _length(path[i - 1], path[i]),
    ];
    final target = lengths.fold<double>(0, (a, b) => a + b) * fraction;
    var walked = 0.0;
    for (var i = 0; i < lengths.length; i++) {
      if (walked + lengths[i] >= target) {
        final t = lengths[i] == 0 ? 0.0 : (target - walked) / lengths[i];
        return lerp(path[i], path[i + 1], t);
      }
      walked += lengths[i];
    }
    return path.last;
  }

  /// Point entre [a] et [b] à la fraction [t].
  static GeoPointModel lerp(GeoPointModel a, GeoPointModel b, double t) =>
      GeoPointModel(
        a.latitude + (b.latitude - a.latitude) * t,
        a.longitude + (b.longitude - a.longitude) * t,
      );

  static double _length(GeoPointModel a, GeoPointModel b) {
    final dLat = b.latitude - a.latitude;
    final dLng =
        (b.longitude - a.longitude) * math.cos(a.latitude * math.pi / 180);
    return math.sqrt(dLat * dLat + dLng * dLng);
  }
}
