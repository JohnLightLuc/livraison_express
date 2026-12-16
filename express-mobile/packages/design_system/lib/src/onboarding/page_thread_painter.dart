import 'package:flutter/material.dart';

/// Fil d'une introduction : un trajet vertical dont les étapes se remplissent.
class PageThreadPainter extends CustomPainter {
  /// Crée le peintre ; [page] est la position fractionnaire du défilement.
  const PageThreadPainter({
    required this.count,
    required this.page,
    required this.track,
    required this.done,
    required this.marker,
    required this.node,
    required this.markerRadius,
  });

  /// Nombre d'étapes.
  final int count;

  /// Position fractionnaire (1,5 = à mi-chemin entre la 2e et la 3e étape).
  final double page;

  /// Couleur du fil restant à parcourir.
  final Color track;

  /// Couleur du fil déjà parcouru.
  final Color done;

  /// Couleur du repère qui avance sur le fil.
  final Color marker;

  /// Couleur du centre des étapes.
  final Color node;

  /// Rayon du repère mobile.
  final double markerRadius;

  static const double _width = 3;
  static const double _nodeRadius = 4.5;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final top = markerRadius;
    final span = size.height - markerRadius * 2;
    final step = count > 1 ? span / (count - 1) : 0.0;
    final progressY = top + page.clamp(0.0, count - 1.0) * step;
    final line = Paint()
      ..strokeWidth = _width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, top), Offset(x, top + span), line..color = track);
    canvas.drawLine(Offset(x, top), Offset(x, progressY), line..color = done);
    for (var i = 0; i < count; i++) {
      final reached = page >= i - 0.01;
      final center = Offset(x, top + i * step);
      canvas.drawCircle(center, _nodeRadius, Paint()..color = node);
      canvas.drawCircle(
        center,
        _nodeRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = reached ? done : track,
      );
    }
    canvas.drawCircle(
      Offset(x, progressY),
      markerRadius,
      Paint()..color = marker,
    );
    canvas.drawCircle(
      Offset(x, progressY),
      markerRadius * 0.4,
      Paint()..color = node,
    );
  }

  @override
  bool shouldRepaint(PageThreadPainter old) =>
      old.page != page ||
      old.count != count ||
      old.track != track ||
      old.done != done ||
      old.marker != marker ||
      old.node != node;
}
