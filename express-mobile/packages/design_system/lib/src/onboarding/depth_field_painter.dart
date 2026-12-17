import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'topo_contours.dart';

/// Fond en trois plans : halos de couleur, courbes de niveau, petits points proches.
///
/// Chaque plan défile à sa vitesse : le relief lentement, les points plus vite.
class DepthFieldPainter extends CustomPainter {
  /// Crée le peintre ; [page] est la position fractionnaire du défilement.
  const DepthFieldPainter({
    required this.page,
    required this.line,
    required this.glow,
    required this.near,
  });

  /// Position du défilement.
  final double page;

  /// Couleur des courbes de niveau.
  final Color line;

  /// Couleur du halo principal.
  final Color glow;

  /// Couleur des petits points proches et du second halo.
  final Color near;

  static const double _reliefDepth = 0.16;
  static const double _reliefOverscan = 1.8;
  static const double _dotsZone = 0.58;

  // x, y (fractions), rayon, profondeur des petits points proches.
  static const List<List<double>> _dots = [
    [0.08, 0.35, 5, 0.55],
    [0.92, 0.12, 4, 0.7],
    [0.78, 0.8, 6, 0.6],
    [0.22, 0.7, 3.5, 0.85],
    [0.55, 0.05, 4.5, 0.75],
    [0.65, 0.5, 3, 0.9],
  ];

  double _wrap(double value, double length) =>
      ((value % length) + length) % length;

  void _halo(Canvas canvas, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    _halo(
      canvas,
      Offset(size.width * 0.95, size.height * (0.12 - page * 0.05)),
      size.width * 0.75,
      near.withValues(alpha: 0.3),
    );
    _halo(
      canvas,
      Offset(size.width * 0.05, size.height * (0.85 - page * 0.09)),
      size.width * 0.85,
      glow.withValues(alpha: 0.16),
    );

    final relief = TopoContours.pathsFor(
      Size(size.width, size.height * _reliefOverscan),
    );
    canvas
      ..save()
      ..translate(0, -size.height * (0.1 + page * _reliefDepth));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        relief[0],
        stroke
          ..strokeWidth = 1
          ..color = line.withValues(alpha: 0.11),
      )
      ..drawPath(
        relief[1],
        stroke
          ..strokeWidth = 1.6
          ..color = line.withValues(alpha: 0.2),
      );
    canvas.restore();

    final dotsHeight = size.height * _dotsZone;
    for (final d in _dots) {
      final y = _wrap(d[1] * dotsHeight - page * d[3] * dotsHeight, dotsHeight);
      final x = d[0] * size.width + math.sin(page * d[3] * 3) * 14;
      canvas.drawCircle(
        Offset(x, y),
        d[2],
        Paint()..color = near.withValues(alpha: 0.25 + 0.4 * d[3]),
      );
    }
  }

  @override
  bool shouldRepaint(DepthFieldPainter old) =>
      old.page != page ||
      old.line != line ||
      old.glow != glow ||
      old.near != near;
}
