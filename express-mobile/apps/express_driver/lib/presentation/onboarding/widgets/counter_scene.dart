import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 2 : un billet, un sélecteur − / + et une flèche qui monte.
class CounterScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const CounterScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.banknote(box(s, 0.28, 0.4, 0.44, 0.2)),
        color: brand,
        width: 4,
        end: 0.6,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.stepper(
          Offset(s.width * 0.14, s.height * 0.5),
          s.width * 0.07,
          plus: false,
        ),
        color: brand,
        start: 0.3,
        end: 0.8,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.stepper(
          Offset(s.width * 0.86, s.height * 0.5),
          s.width * 0.07,
          plus: true,
        ),
        color: brand,
        start: 0.4,
        end: 0.9,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, _) => LineArtShapes.arrow(
          Offset(s.width * 0.5, s.height * 0.36),
          Offset(s.width * 0.5, s.height * 0.16),
          0,
        ),
        color: accent,
        width: 4,
        start: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.3, s.height * 0.76),
          s.width * 0.07,
        ),
        color: accent,
        start: 0.6,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.7, s.height * 0.78),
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
