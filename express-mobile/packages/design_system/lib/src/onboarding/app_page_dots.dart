import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import 'page_thread_painter.dart';

/// Fil de progression vertical : une étape par page, un repère qui le parcourt.
class AppPageDots extends StatelessWidget {
  /// Crée le fil ; [page] est la position fractionnaire du défilement.
  const AppPageDots({required this.count, required this.page, super.key});

  /// Nombre de pages.
  final int count;

  /// Page courante, fractionnaire (1,5 = à mi-chemin entre la 2e et la 3e).
  final double page;

  static const double _width = 22;
  static const double _stepHeight = 34;
  static const double _markerRadius = 8;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return CustomPaint(
      size: Size(_width, (count - 1) * _stepHeight + _markerRadius * 2),
      painter: PageThreadPainter(
        count: count,
        page: page,
        track: tokens.lineStrong,
        done: tokens.brand,
        marker: tokens.accent,
        node: tokens.surface100,
        markerRadius: _markerRadius,
      ),
    );
  }
}
