import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import 'skyline_painter.dart';

/// Silhouette de ville pour le bas d'une scène d'introduction.
class AppSceneSkyline extends StatelessWidget {
  /// Crée la silhouette ; [height] est sa hauteur.
  const AppSceneSkyline({this.height = 150, super.key});

  /// Hauteur de la silhouette.
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: SkylinePainter(
          body: tokens.brand.withValues(alpha: 0.16),
          lights: tokens.accent.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
