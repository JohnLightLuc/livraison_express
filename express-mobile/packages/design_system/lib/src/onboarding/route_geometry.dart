import 'dart:ui';

/// Tracé en S d'une scène : du coin bas-gauche au coin haut-droit.
abstract final class RouteGeometry {
  /// Chemin adapté à [size].
  static Path pathFor(Size size) => Path()
    ..moveTo(size.width * 0.08, size.height * 0.86)
    ..cubicTo(
      size.width * 0.45,
      size.height * 0.92,
      size.width * 0.2,
      size.height * 0.42,
      size.width * 0.52,
      size.height * 0.5,
    )
    ..cubicTo(
      size.width * 0.78,
      size.height * 0.56,
      size.width * 0.62,
      size.height * 0.14,
      size.width * 0.92,
      size.height * 0.16,
    );
}
