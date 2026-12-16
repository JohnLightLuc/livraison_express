import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 3 : un trajet vivant, une moto dont les roues tournent, une arrivée.
class TrackScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const TrackScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.route(box(s, 0.08, 0.1, 0.84, 0.46)),
        color: brand,
        width: 4,
        dash: true,
        end: 0.7,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.moto(box(s, 0.22, 0.58, 0.56, 0.3)),
        color: brand,
        width: 4,
        start: 0.2,
        end: 0.9,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, phase) {
          final r = box(s, 0.22, 0.58, 0.56, 0.3);
          return LineArtShapes.spokes(
            Offset(r.left + r.width * 0.2, r.top + r.height * 0.72),
            r.width * 0.15,
            phase,
          );
        },
        color: accent,
        width: 3,
        start: 0.7,
      ),
      LineStroke(
        build: (s, phase) {
          final r = box(s, 0.22, 0.58, 0.56, 0.3);
          return LineArtShapes.spokes(
            Offset(r.left + r.width * 0.8, r.top + r.height * 0.72),
            r.width * 0.15,
            phase,
          );
        },
        color: accent,
        width: 3,
        start: 0.7,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.pin(
          Offset(s.width * 0.9, s.height * 0.12),
          s.height * 0.16,
        ),
        color: accent,
        width: 4,
        start: 0.5,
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
