import 'package:flutter/material.dart';

import 'route_geometry.dart';

/// Trajet en pointillés qui se trace progressivement, avec une tête lumineuse.
class RoutePainter extends CustomPainter {
  /// Crée le peintre ; [progress] va de 0 à 1.
  const RoutePainter({
    required this.progress,
    required this.base,
    required this.line,
    required this.head,
  });

  /// Avancement du tracé.
  final double progress;

  /// Couleur du trajet entier (pâle).
  final Color base;

  /// Couleur du trait déjà tracé.
  final Color line;

  /// Couleur de la tête.
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    final path = RouteGeometry.pathFor(size);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = base,
    );
    final length = metric.length * progress;
    canvas.drawPath(
      metric.extractPath(0, length),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = line,
    );
    final tangent = metric.getTangentForOffset(length);
    if (tangent != null) {
      canvas
        ..drawCircle(
          tangent.position,
          11,
          Paint()..color = head.withValues(alpha: 0.3),
        )
        ..drawCircle(tangent.position, 6, Paint()..color = head);
    }
  }

  @override
  bool shouldRepaint(RoutePainter old) =>
      old.progress != progress ||
      old.base != base ||
      old.line != line ||
      old.head != head;
}
