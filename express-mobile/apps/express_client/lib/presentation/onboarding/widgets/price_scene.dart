import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 2 : deux étiquettes de prix et des flèches qui s'échangent.
class PriceScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const PriceScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final brand = tokens.brand;
    final accent = tokens.accent;
    final progress = (1 - delta.abs() * 1.1).clamp(0.0, 1.0);
    Rect box(Size s, double x, double y, double w, double h) =>
        Rect.fromLTWH(s.width * x, s.height * y, s.width * w, s.height * h);
    final main = <LineStroke>[
      LineStroke(
        build: (s, _) => LineArtShapes.tag(box(s, 0.1, 0.2, 0.5, 0.17)),
        color: brand,
        width: 4,
        end: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.arrow(
          Offset(s.width * 0.34, s.height * 0.4),
          Offset(s.width * 0.5, s.height * 0.5),
          28,
        ),
        color: brand,
        start: 0.4,
        end: 0.8,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, _) => LineArtShapes.tag(box(s, 0.4, 0.52, 0.5, 0.17)),
        color: accent,
        width: 4,
        start: 0.25,
        end: 0.75,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.arrow(
          Offset(s.width * 0.62, s.height * 0.5),
          Offset(s.width * 0.46, s.height * 0.4),
          -28,
        ),
        color: accent,
        start: 0.55,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.78, s.height * 0.24),
          s.width * 0.07,
        ),
        color: accent,
        start: 0.6,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.2, s.height * 0.74),
          s.width * 0.06,
        ),
        color: accent,
        start: 0.7,
      ),
    ];
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.35,
          axis: Axis.vertical,
          child: const AppFlowLines(),
        ),
        AppParallaxLayer(
          delta: delta,
          axis: Axis.vertical,
          child: AppLineDrawing(strokes: main, progress: progress),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.25,
          axis: Axis.vertical,
          child: AppLineDrawing(strokes: highlight, progress: progress),
        ),
      ],
    );
  }
}
