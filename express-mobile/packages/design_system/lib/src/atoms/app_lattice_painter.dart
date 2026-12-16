import 'package:flutter/rendering.dart';

/// Peint un quadrillage losangé de traits fins (motif d'accueil).
class AppLatticePainter extends CustomPainter {
  /// Crée le peintre.
  const AppLatticePainter({
    required this.color,
    this.spacing = 24,
    this.strokeWidth = 1,
  });

  /// Couleur des traits.
  final Color color;

  /// Écart entre deux traits parallèles.
  final double spacing;

  /// Épaisseur des traits.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final span = size.width + size.height;
    for (double d = -size.height; d < span; d += spacing) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(d + size.height, 0),
        Offset(d, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(AppLatticePainter old) =>
      old.color != color ||
      old.spacing != spacing ||
      old.strokeWidth != strokeWidth;
}
