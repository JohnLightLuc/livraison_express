import 'package:flutter/material.dart';

import 'line_stroke.dart';

/// Dessine des traits qui se tracent progressivement, comme à la plume.
class LineArtPainter extends CustomPainter {
  /// Crée le peintre ; [progress] est le tracé global, [phase] l'animation continue.
  const LineArtPainter({
    required this.strokes,
    required this.progress,
    required this.phase,
  });

  /// Traits à dessiner.
  final List<LineStroke> strokes;

  /// Avancement du tracé (0 = rien, 1 = tout).
  final double progress;

  /// Phase de l'animation continue (0 à 1, en boucle).
  final double phase;

  static const double _dash = 11;
  static const double _gap = 10;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      final span = s.end - s.start;
      final t = span <= 0 ? 1.0 : ((progress - s.start) / span).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final eased = Curves.easeInOutCubic.transform(t);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = s.width
        ..color = s.color;
      for (final metric in s.build(size, phase).computeMetrics()) {
        final total = metric.length * eased;
        if (!s.dash) {
          canvas.drawPath(metric.extractPath(0, total), paint);
          continue;
        }
        var at = -phase * (_dash + _gap);
        while (at < total) {
          final from = at.clamp(0.0, total);
          final to = (at + _dash).clamp(0.0, total);
          if (to > from) canvas.drawPath(metric.extractPath(from, to), paint);
          at += _dash + _gap;
        }
      }
    }
  }

  @override
  bool shouldRepaint(LineArtPainter old) =>
      old.progress != progress || old.phase != phase || old.strokes != strokes;
}
