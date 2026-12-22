import 'dart:math' as math;
import 'dart:ui';

/// Plan de ville stylisé : lagune, parcs, rues organiques et un trajet en pointillés.
///
/// Le plan est dessiné une seule fois par taille et par jeu de couleurs.
abstract final class StreetMap {
  static const double _step = 36;
  static const double _tilt = 0.5;

  static ({Size size, Color road, Color casing, Color water, Color park})?
  _mapKey;
  static Picture? _map;
  static Size? _routeSize;
  static Path? _route;

  /// Le plan de [size], rues en [road] cernées de [casing], lagune [water], parcs [park].
  static Picture map(
    Size size, {
    required Color road,
    required Color casing,
    required Color water,
    required Color park,
  }) {
    final key = (
      size: size,
      road: road,
      casing: casing,
      water: water,
      park: park,
    );
    final cached = _map;
    if (cached != null && _mapKey == key) return cached;
    _mapKey = key;
    return _map = _draw(size, road, casing, water, park);
  }

  /// Le trajet pointillé qui serpente sur toute la hauteur de [size].
  static Path route(Size size) {
    final cached = _route;
    if (cached != null && _routeSize == size) return cached;
    _routeSize = size;
    final w = size.width;
    final h = size.height;
    final line = Path()
      ..moveTo(w * 0.82, 0)
      ..cubicTo(w * 0.95, h * 0.1, w * 0.2, h * 0.14, w * 0.3, h * 0.26)
      ..cubicTo(w * 0.4, h * 0.38, w * 0.95, h * 0.36, w * 0.8, h * 0.5)
      ..cubicTo(w * 0.65, h * 0.64, w * 0.05, h * 0.6, w * 0.25, h * 0.76)
      ..cubicTo(w * 0.4, h * 0.88, w * 0.9, h * 0.84, w * 0.7, h);
    final dashed = Path();
    for (final metric in line.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 26) {
        dashed.addPath(metric.extractPath(d, d + 14), Offset.zero);
      }
    }
    return _route = dashed;
  }

  static Picture _draw(
    Size size,
    Color road,
    Color casing,
    Color water,
    Color park,
  ) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & size);
    final w = size.width;
    final h = size.height;

    final lagoon = Path()
      ..moveTo(-20, h * 0.3)
      ..cubicTo(w * 0.3, h * 0.22, w * 0.36, h * 0.4, w * 0.2, h * 0.54)
      ..cubicTo(w * 0.06, h * 0.66, w * 0.34, h * 0.8, -20, h * 0.9)
      ..close();
    final dry = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      lagoon,
    );

    canvas
      ..save()
      ..clipPath(dry);
    final families =
        <({double angle, double spacing, double width, int majorEvery})>[
          (angle: _tilt, spacing: 84.0, width: 3.2, majorEvery: 4),
          (
            angle: _tilt + math.pi / 2,
            spacing: 112.0,
            width: 3.2,
            majorEvery: 3,
          ),
          (angle: _tilt + 0.95, spacing: 300.0, width: 6.5, majorEvery: 1),
        ];
    final lines = [for (final f in families) ..._streets(size, f)];
    final cased = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = casing;
    final open = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = road;
    for (final s in lines) {
      canvas.drawPath(s.$1, cased..strokeWidth = s.$2 + 3);
    }
    for (final s in lines) {
      canvas.drawPath(s.$1, open..strokeWidth = s.$2);
    }
    canvas.restore();

    final green = Paint()..color = park;
    for (final rect in [
      Rect.fromLTWH(w * 0.58, h * 0.12, w * 0.3, h * 0.07),
      Rect.fromLTWH(w * 0.5, h * 0.55, w * 0.34, h * 0.06),
      Rect.fromLTWH(w * 0.12, h * 0.08, w * 0.22, h * 0.05),
      Rect.fromLTWH(w * 0.62, h * 0.86, w * 0.3, h * 0.06),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
        green,
      );
    }
    canvas
      ..drawPath(lagoon, Paint()..color = water)
      ..drawPath(
        lagoon,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = water.withValues(alpha: math.min(1, water.a * 2)),
      );
    return recorder.endRecording();
  }

  static List<(Path, double)> _streets(
    Size size,
    ({double angle, double spacing, double width, int majorEvery}) family,
  ) {
    final dir = Offset(math.cos(family.angle), math.sin(family.angle));
    final normal = Offset(-dir.dy, dir.dx);
    final reach = size.longestSide * 1.3;
    final center = size.center(Offset.zero);
    final count = (reach / family.spacing).ceil();
    final result = <(Path, double)>[];
    for (var k = -count; k <= count; k++) {
      final path = Path();
      var first = true;
      for (var t = -reach; t <= reach; t += _step) {
        final base = center + dir * t + normal * (k * family.spacing);
        final p =
            base +
            Offset(
              math.sin(base.dy * 0.006 + k * 0.7) * 22 +
                  math.sin(base.dx * 0.013) * 6,
              math.cos(base.dx * 0.005 + k * 1.3) * 22,
            );
        if (first) {
          path.moveTo(p.dx, p.dy);
          first = false;
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      final major = k % family.majorEvery == 0;
      result.add((path, major ? family.width * 1.9 : family.width));
    }
    return result;
  }
}
