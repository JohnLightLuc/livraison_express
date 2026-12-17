import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Éléments de décor répartis sur trois plans qui défilent à des vitesses différentes.
class DepthFieldPainter extends CustomPainter {
  /// Crée le peintre ; [page] est la position fractionnaire du défilement.
  const DepthFieldPainter({
    required this.page,
    required this.far,
    required this.near,
  });

  /// Position du défilement.
  final double page;

  /// Couleur des grands cercles lointains.
  final Color far;

  /// Couleur des petits points proches.
  final Color near;

  // x, y (fractions), rayon, profondeur : plus la profondeur est grande, plus
  // l'élément est proche et se déplace vite.
  static const List<List<double>> _rings = [
    [0.15, 0.2, 150, 0.1],
    [0.9, 0.62, 110, 0.14],
    [0.3, 0.95, 90, 0.12],
  ];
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

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in _rings) {
      final y = _wrap(
        r[1] * size.height - page * r[3] * size.height,
        size.height,
      );
      final x = r[0] * size.width + math.sin(page * r[3] * 4) * 10;
      canvas.drawCircle(
        Offset(x, y),
        r[2],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = far.withValues(alpha: 0.1),
      );
    }
    for (final d in _dots) {
      final y = _wrap(
        d[1] * size.height - page * d[3] * size.height,
        size.height,
      );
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
      old.page != page || old.far != far || old.near != near;
}
