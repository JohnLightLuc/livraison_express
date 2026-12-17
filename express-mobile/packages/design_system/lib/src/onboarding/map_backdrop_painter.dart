import 'package:flutter/material.dart';

import 'street_map.dart';

/// Fond en plan de ville : le plan défile lentement, le trajet doré plus vite.
class MapBackdropPainter extends CustomPainter {
  /// Crée le peintre ; [page] est la position fractionnaire du défilement.
  const MapBackdropPainter({
    required this.page,
    required this.road,
    required this.casing,
    required this.water,
    required this.park,
    required this.route,
    required this.fade,
  });

  /// Position du défilement.
  final double page;

  /// Couleur des rues.
  final Color road;

  /// Couleur du liseré des rues.
  final Color casing;

  /// Couleur de la lagune.
  final Color water;

  /// Couleur des parcs.
  final Color park;

  /// Couleur du trajet pointillé.
  final Color route;

  /// Teinte de la page, qui estompe le plan sous le texte.
  final Color fade;

  static const double _mapDepth = 0.16;
  static const double _routeDepth = 0.34;
  static const double _mapOverscan = 1.8;
  static const double _routeOverscan = 2.4;
  static const double _fadeStart = 0.42;

  @override
  void paint(Canvas canvas, Size size) {
    final map = StreetMap.map(
      Size(size.width, size.height * _mapOverscan),
      road: road,
      casing: casing,
      water: water,
      park: park,
    );
    canvas
      ..save()
      ..translate(0, -size.height * (0.05 + page * _mapDepth))
      ..drawPicture(map)
      ..restore()
      ..save()
      ..translate(0, -size.height * page * _routeDepth)
      ..drawPath(
        StreetMap.route(Size(size.width, size.height * _routeOverscan)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = route,
      )
      ..restore();
    final zone = Rect.fromLTWH(
      0,
      size.height * _fadeStart,
      size.width,
      size.height * (1 - _fadeStart),
    );
    canvas.drawRect(
      zone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fade.withValues(alpha: 0),
            fade.withValues(alpha: 0.86),
            fade.withValues(alpha: 0.92),
          ],
          stops: const [0, 0.38, 1],
        ).createShader(zone),
    );
  }

  @override
  bool shouldRepaint(MapBackdropPainter old) =>
      old.page != page ||
      old.road != road ||
      old.casing != casing ||
      old.water != water ||
      old.park != park ||
      old.route != route ||
      old.fade != fade;
}
