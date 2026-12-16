import 'package:flutter/material.dart';

/// Dessine la silhouette d'une ville (immeubles, tour, fenêtres allumées).
class SkylinePainter extends CustomPainter {
  /// Crée le peintre ; [lights] colore les fenêtres.
  const SkylinePainter({required this.body, required this.lights});

  /// Couleur des immeubles.
  final Color body;

  /// Couleur des fenêtres allumées.
  final Color lights;

  // x, largeur et hauteur en fractions de la largeur / hauteur disponibles.
  static const List<(double, double, double)> _towers = [
    (0.00, 0.10, 0.42),
    (0.09, 0.08, 0.62),
    (0.16, 0.11, 0.50),
    (0.26, 0.07, 0.78),
    (0.32, 0.12, 0.55),
    (0.43, 0.09, 0.90),
    (0.51, 0.11, 0.60),
    (0.61, 0.08, 0.72),
    (0.68, 0.12, 0.48),
    (0.79, 0.09, 0.66),
    (0.87, 0.13, 0.52),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = body;
    final window = Paint()..color = lights;
    for (final (x, w, h) in _towers) {
      final rect = Rect.fromLTWH(
        x * size.width,
        size.height * (1 - h),
        w * size.width + 1,
        size.height * h,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        paint,
      );
      for (var row = 0; row < 6; row++) {
        for (var col = 0; col < 2; col++) {
          if ((row + col + (x * 10).round()) % 3 == 0) continue;
          canvas.drawRect(
            Rect.fromLTWH(
              rect.left + rect.width * (0.22 + col * 0.38),
              rect.top + 12 + row * 16,
              rect.width * 0.18,
              5,
            ),
            window,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(SkylinePainter old) =>
      old.body != body || old.lights != lights;
}
