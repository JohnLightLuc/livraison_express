import 'dart:math' as math;
import 'dart:ui';

/// Formes en traits fins pour les illustrations d'introduction (chemins à tracer).
abstract final class LineArtShapes {
  /// Lettre E de la marque : haut, fond et montant d'un seul trait, barre centrale à part.
  static Path letterE(Rect r) {
    final mid = r.top + r.height / 2;
    return Path()
      ..moveTo(r.right, r.top)
      ..lineTo(r.left, r.top)
      ..lineTo(r.left, r.bottom)
      ..lineTo(r.right, r.bottom)
      ..moveTo(r.left, mid)
      ..lineTo(r.left + r.width * 0.78, mid);
  }

  /// Téléphone : contour, haut-parleur et barre d'accueil.
  static Path phone(Rect r) => Path()
    ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.16)))
    ..moveTo(r.center.dx - r.width * 0.12, r.top + r.height * 0.05)
    ..lineTo(r.center.dx + r.width * 0.12, r.top + r.height * 0.05)
    ..moveTo(r.center.dx - r.width * 0.18, r.bottom - r.height * 0.04)
    ..lineTo(r.center.dx + r.width * 0.18, r.bottom - r.height * 0.04);

  /// Champ de saisie arrondi.
  static Path field(Rect r) =>
      Path()
        ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)));

  /// Épingle de lieu : goutte pointant vers [base], de hauteur [height].
  static Path pin(Offset base, double height) {
    final r = height * 0.34;
    final c = Offset(base.dx, base.dy - height * 0.66);
    return Path()
      ..moveTo(base.dx, base.dy)
      ..cubicTo(
        base.dx - r * 1.1,
        base.dy - height * 0.36,
        c.dx - r,
        c.dy + r * 0.3,
        c.dx - r,
        c.dy,
      )
      ..arcToPoint(Offset(c.dx + r, c.dy), radius: Radius.circular(r))
      ..cubicTo(
        c.dx + r,
        c.dy + r * 0.3,
        base.dx + r * 1.1,
        base.dy - height * 0.36,
        base.dx,
        base.dy,
      )
      ..addOval(Rect.fromCircle(center: c, radius: r * 0.38));
  }

  /// Moto de livraison : roues, cadre, selle, guidon et caisse.
  static Path moto(Rect r) {
    Offset p(double x, double y) =>
        Offset(r.left + r.width * x, r.top + r.height * y);
    final wheel = r.width * 0.15;
    final rear = p(0.2, 0.72);
    final front = p(0.8, 0.72);
    return Path()
      ..addOval(Rect.fromCircle(center: rear, radius: wheel))
      ..addOval(Rect.fromCircle(center: front, radius: wheel))
      ..moveTo(rear.dx, rear.dy)
      ..lineTo(p(0.4, 0.46).dx, p(0.4, 0.46).dy)
      ..lineTo(p(0.62, 0.46).dx, p(0.62, 0.46).dy)
      ..lineTo(p(0.7, 0.72).dx, p(0.7, 0.72).dy)
      ..lineTo(rear.dx, rear.dy)
      ..moveTo(p(0.62, 0.46).dx, p(0.62, 0.46).dy)
      ..lineTo(p(0.74, 0.26).dx, p(0.74, 0.26).dy)
      ..lineTo(p(0.84, 0.24).dx, p(0.84, 0.24).dy)
      ..moveTo(p(0.74, 0.26).dx, p(0.74, 0.26).dy)
      ..lineTo(front.dx, front.dy)
      ..moveTo(p(0.34, 0.4).dx, p(0.34, 0.4).dy)
      ..lineTo(p(0.52, 0.4).dx, p(0.52, 0.4).dy)
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            r.left + r.width * 0.02,
            r.top + r.height * 0.1,
            r.width * 0.26,
            r.height * 0.26,
          ),
          Radius.circular(r.width * 0.03),
        ),
      );
  }

  /// Rayons de roue qui tournent avec [phase] (0 à 1).
  static Path spokes(Offset center, double radius, double phase) {
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final a = phase * 2 * math.pi + i * math.pi / 3;
      final d = Offset(math.cos(a), math.sin(a)) * radius * 0.85;
      path
        ..moveTo(center.dx - d.dx, center.dy - d.dy)
        ..lineTo(center.dx + d.dx, center.dy + d.dy);
    }
    return path;
  }

  /// Billet de banque : contour, cercle central et coins.
  static Path banknote(Rect r) => Path()
    ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height * 0.14)))
    ..addOval(Rect.fromCircle(center: r.center, radius: r.height * 0.24))
    ..addOval(
      Rect.fromCircle(
        center: Offset(r.left + r.width * 0.14, r.center.dy),
        radius: r.height * 0.05,
      ),
    )
    ..addOval(
      Rect.fromCircle(
        center: Offset(r.right - r.width * 0.14, r.center.dy),
        radius: r.height * 0.05,
      ),
    );

  /// Pièce : cercle et arc intérieur.
  static Path coin(Offset center, double radius) => Path()
    ..addOval(Rect.fromCircle(center: center, radius: radius))
    ..addArc(
      Rect.fromCircle(center: center, radius: radius * 0.62),
      -math.pi * 0.2,
      math.pi * 0.9,
    );

  /// Portefeuille : corps, rabat et fermoir.
  static Path wallet(Rect r) => Path()
    ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height * 0.16)))
    ..moveTo(r.left + r.width * 0.06, r.top + r.height * 0.28)
    ..lineTo(r.right - r.width * 0.06, r.top + r.height * 0.28)
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          r.right - r.width * 0.34,
          r.top + r.height * 0.42,
          r.width * 0.34,
          r.height * 0.28,
        ),
        Radius.circular(r.height * 0.1),
      ),
    )
    ..addOval(
      Rect.fromCircle(
        center: Offset(r.right - r.width * 0.2, r.top + r.height * 0.56),
        radius: r.height * 0.03,
      ),
    );

  /// Étiquette de prix : contour, trou et ficelle.
  static Path tag(Rect r) => Path()
    ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height * 0.3)))
    ..addOval(
      Rect.fromCircle(
        center: Offset(r.left + r.height * 0.45, r.center.dy),
        radius: r.height * 0.1,
      ),
    )
    ..moveTo(r.left + r.width * 0.42, r.center.dy - r.height * 0.12)
    ..lineTo(r.left + r.width * 0.78, r.center.dy - r.height * 0.12)
    ..moveTo(r.left + r.width * 0.42, r.center.dy + r.height * 0.14)
    ..lineTo(r.left + r.width * 0.62, r.center.dy + r.height * 0.14);

  /// Soleil : disque et rayons qui tournent doucement avec [phase].
  static Path sun(Offset center, double radius, double phase) {
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    for (var i = 0; i < 10; i++) {
      final a = phase * math.pi / 5 + i * math.pi / 5;
      final from = center + Offset(math.cos(a), math.sin(a)) * radius * 1.35;
      final to = center + Offset(math.cos(a), math.sin(a)) * radius * 1.75;
      path
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy);
    }
    return path;
  }

  /// Coche.
  static Path check(Rect r) => Path()
    ..moveTo(r.left, r.center.dy)
    ..lineTo(r.left + r.width * 0.38, r.bottom)
    ..lineTo(r.right, r.top);

  /// Courbe de gains qui monte, avec axes.
  static Path chart(Rect r) => Path()
    ..moveTo(r.left, r.top)
    ..lineTo(r.left, r.bottom)
    ..lineTo(r.right, r.bottom)
    ..moveTo(r.left + r.width * 0.08, r.bottom - r.height * 0.15)
    ..lineTo(r.left + r.width * 0.32, r.bottom - r.height * 0.4)
    ..lineTo(r.left + r.width * 0.52, r.bottom - r.height * 0.3)
    ..lineTo(r.left + r.width * 0.78, r.bottom - r.height * 0.72)
    ..lineTo(r.right - r.width * 0.02, r.bottom - r.height * 0.9);

  /// Flèche courbe de [from] vers [to], bombée de [bend].
  static Path arrow(Offset from, Offset to, double bend) {
    final mid = Offset.lerp(from, to, 0.5)!;
    final dir = to - from;
    final normal = Offset(-dir.dy, dir.dx) / dir.distance;
    final control = mid + normal * bend;
    final tangent = to - control;
    final angle = math.atan2(tangent.dy, tangent.dx);
    const head = 12.0;
    Offset wing(double da) =>
        to - Offset(math.cos(angle + da), math.sin(angle + da)) * head;
    return Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy)
      ..moveTo(wing(0.5).dx, wing(0.5).dy)
      ..lineTo(to.dx, to.dy)
      ..lineTo(wing(-0.5).dx, wing(-0.5).dy);
  }

  /// Trajet en S, du bas-gauche de [r] à son haut-droit.
  static Path route(Rect r) {
    Offset p(double x, double y) =>
        Offset(r.left + r.width * x, r.top + r.height * y);
    return Path()
      ..moveTo(p(0.04, 0.96).dx, p(0.04, 0.96).dy)
      ..cubicTo(
        p(0.5, 1).dx,
        p(0.5, 1).dy,
        p(0.1, 0.5).dx,
        p(0.1, 0.5).dy,
        p(0.5, 0.52).dx,
        p(0.5, 0.52).dy,
      )
      ..cubicTo(
        p(0.84, 0.54).dx,
        p(0.84, 0.54).dy,
        p(0.56, 0.06).dx,
        p(0.56, 0.06).dy,
        p(0.96, 0.04).dx,
        p(0.96, 0.04).dy,
      );
  }

  /// Arcs de radar autour de [center], qui s'élargissent avec [phase].
  static Path radar(Offset center, double radius, double phase) {
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final t = (phase + i / 3) % 1;
      final rect = Rect.fromCircle(
        center: center,
        radius: radius * (0.25 + 0.75 * t),
      );
      path
        ..addArc(rect, -math.pi * 0.85, math.pi * 0.7)
        ..addArc(rect, math.pi * 0.15, math.pi * 0.7);
    }
    return path;
  }

  /// Cercle avec un signe moins (false) ou plus (true) au centre.
  static Path stepper(Offset center, double radius, {required bool plus}) {
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.45, center.dy)
      ..lineTo(center.dx + radius * 0.45, center.dy);
    if (plus) {
      path
        ..moveTo(center.dx, center.dy - radius * 0.45)
        ..lineTo(center.dx, center.dy + radius * 0.45);
    }
    return path;
  }
}
