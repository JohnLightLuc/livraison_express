import 'package:flutter/material.dart';

import 'glyph_shape.dart';

/// Dessine la forme intermédiaire entre [from] et [to], et un point qui en fait le tour.
class GlyphMorphPainter extends CustomPainter {
  /// Crée le peintre ; [morph] va de 0 (= [from]) à 1 (= [to]), [orbit] de 0 à 1 en boucle.
  const GlyphMorphPainter({
    required this.from,
    required this.to,
    required this.morph,
    required this.orbit,
    required this.color,
    required this.dotColor,
    required this.width,
  });

  /// Forme de départ.
  final GlyphShape from;

  /// Forme d'arrivée.
  final GlyphShape to;

  /// Avancement de la transformation.
  final double morph;

  /// Position du point sur le trait principal.
  final double orbit;

  /// Couleur du trait.
  final Color color;

  /// Couleur du point qui fait le tour.
  final Color dotColor;

  /// Épaisseur du trait.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final origin = size.center(Offset.zero);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset? lead;
    for (var i = 0; i < GlyphShape.contourCount; i++) {
      final a = from.contours[i];
      final b = to.contours[i];
      if (a.isEmpty && b.isEmpty) continue;
      final weight =
          (a.isEmpty ? 0.0 : 1.0) * (1 - morph) +
          (b.isEmpty ? 0.0 : 1.0) * morph;
      if (weight < 0.02) continue;
      final path = Path();
      for (var k = 0; k < GlyphShape.pointCount; k++) {
        final pa = a.isEmpty ? b[k] : a[k];
        final pb = b.isEmpty ? a[k] : b[k];
        final p = origin + Offset.lerp(pa, pb, morph)! * side;
        if (k == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
        if (i == 0 && k == ((GlyphShape.pointCount - 1) * orbit).round()) {
          lead = p;
        }
      }
      canvas.drawPath(path, stroke..color = color.withValues(alpha: weight));
    }
    if (lead != null) {
      canvas.drawCircle(lead, width * 1.7, Paint()..color = dotColor);
    }
  }

  @override
  bool shouldRepaint(GlyphMorphPainter old) =>
      old.from != from ||
      old.to != to ||
      old.morph != morph ||
      old.orbit != orbit ||
      old.color != color ||
      old.dotColor != dotColor ||
      old.width != width;
}
