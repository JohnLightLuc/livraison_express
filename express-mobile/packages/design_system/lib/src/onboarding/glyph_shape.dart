import 'dart:math' as math;
import 'dart:ui';

/// Forme à traits fins échantillonnée en points, prête à se transformer en une autre.
///
/// Les points sont centrés et normalisés dans un carré de côté 1, chaque trait
/// ayant le même nombre de points pour que deux formes s'interpolent point à point.
class GlyphShape {
  GlyphShape._(this.contours);

  /// Échantillonne [path] : au plus [contourCount] traits de [pointCount] points.
  factory GlyphShape.fromPath(Path path) {
    final metrics = path.computeMetrics().toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final raw = <List<Offset>>[
      for (final metric in metrics.take(contourCount))
        [
          for (var i = 0; i < pointCount; i++)
            metric
                .getTangentForOffset(metric.length * i / (pointCount - 1))!
                .position,
        ],
    ];
    final bounds = raw
        .expand((points) => points)
        .fold<Rect?>(
          null,
          (box, p) => box == null
              ? Rect.fromLTWH(p.dx, p.dy, 0, 0)
              : box.expandToInclude(Rect.fromLTWH(p.dx, p.dy, 0, 0)),
        );
    final box = bounds ?? Rect.zero;
    final scale = 1 / math.max(math.max(box.width, box.height), 1);
    final center = box.center;
    return GlyphShape._([
      for (var i = 0; i < contourCount; i++)
        i < raw.length
            ? [for (final p in raw[i]) (p - center) * scale]
            : const <Offset>[],
    ]);
  }

  /// Nombre maximal de traits d'une forme.
  static const int contourCount = 6;

  /// Nombre de points par trait.
  static const int pointCount = 96;

  /// Traits, centrés sur l'origine et contenus dans un carré de côté 1 ; un trait vide est absent.
  final List<List<Offset>> contours;
}
