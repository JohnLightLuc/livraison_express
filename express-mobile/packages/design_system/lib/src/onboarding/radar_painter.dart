import 'package:flutter/material.dart';

/// Anneaux qui s'élargissent depuis le centre, comme un radar.
class RadarPainter extends CustomPainter {
  /// Crée le peintre ; [progress] va de 0 à 1 en boucle.
  const RadarPainter({required this.progress, required this.color});

  /// Avancement de la boucle.
  final double progress;

  /// Couleur des anneaux.
  final Color color;

  static const int _rings = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    for (var i = 0; i < _rings; i++) {
      final t = (progress + i / _rings) % 1;
      canvas.drawCircle(
        center,
        maxRadius * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color.withValues(alpha: (1 - t) * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(RadarPainter old) =>
      old.progress != progress || old.color != color;
}
