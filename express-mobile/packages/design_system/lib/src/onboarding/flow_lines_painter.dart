import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Courbes fluides qui ondulent lentement, pour l'arrière-plan d'une scène.
class FlowLinesPainter extends CustomPainter {
  /// Crée le peintre ; [phase] va de 0 à 1 en boucle.
  const FlowLinesPainter({required this.phase, required this.color});

  /// Phase de l'animation.
  final double phase;

  /// Couleur des courbes.
  final Color color;

  static const int _lines = 6;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _lines; i++) {
      final path = Path();
      final base = size.height * (0.18 + i * 0.13);
      final amplitude = size.height * (0.035 + 0.012 * i);
      for (var x = 0.0; x <= size.width; x += 6) {
        final t = x / size.width * 2 * math.pi;
        final y =
            base +
            amplitude * math.sin(t * (1 + i * 0.18) + phase * 2 * math.pi + i);
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.07 + 0.03 * (i % 3)),
      );
    }
  }

  @override
  bool shouldRepaint(FlowLinesPainter old) =>
      old.phase != phase || old.color != color;
}
