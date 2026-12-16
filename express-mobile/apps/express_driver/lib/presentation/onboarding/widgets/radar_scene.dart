import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 1 : un radar de courses autour d'une moto.
class RadarScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const RadarScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.moto(box(s, 0.34, 0.42, 0.32, 0.2)),
        color: brand,
        width: 4,
        end: 0.7,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, phase) => LineArtShapes.radar(
          Offset(s.width * 0.5, s.height * 0.52),
          s.width * 0.42,
          phase,
        ),
        color: accent,
        width: 3.5,
        end: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.pin(
          Offset(s.width * 0.18, s.height * 0.3),
          s.height * 0.14,
        ),
        color: accent,
        width: 4,
        start: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.pin(
          Offset(s.width * 0.82, s.height * 0.8),
          s.height * 0.14,
        ),
        color: accent,
        width: 4,
        start: 0.65,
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
