import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 1 : un téléphone, un départ, un trajet pointillé et une destination.
class OrderScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const OrderScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.phone(box(s, 0.33, 0.12, 0.34, 0.76)),
        color: brand,
        width: 4,
        end: 0.55,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.field(box(s, 0.38, 0.32, 0.24, 0.07)),
        color: brand,
        start: 0.35,
        end: 0.7,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.field(box(s, 0.38, 0.44, 0.24, 0.07)),
        color: brand,
        start: 0.45,
        end: 0.8,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, _) => LineArtShapes.route(box(s, 0.12, 0.3, 0.76, 0.56)),
        color: accent,
        width: 4,
        dash: true,
        start: 0.3,
        end: 0.9,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.pin(
          Offset(s.width * 0.14, s.height * 0.84),
          s.height * 0.16,
        ),
        color: accent,
        width: 4,
        start: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.pin(
          Offset(s.width * 0.86, s.height * 0.3),
          s.height * 0.16,
        ),
        color: accent,
        width: 4,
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
