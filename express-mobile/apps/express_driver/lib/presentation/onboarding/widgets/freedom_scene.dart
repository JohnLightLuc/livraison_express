import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 4 : une moto sur une route fluide, sous un soleil qui tourne.
class FreedomScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const FreedomScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.moto(box(s, 0.2, 0.4, 0.6, 0.32)),
        color: brand,
        width: 4,
        end: 0.7,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, phase) => LineArtShapes.sun(
          Offset(s.width * 0.74, s.height * 0.22),
          s.width * 0.08,
          phase,
        ),
        color: accent,
        width: 4,
        end: 0.6,
      ),
      LineStroke(
        build: (s, phase) {
          final r = box(s, 0.2, 0.4, 0.6, 0.32);
          return LineArtShapes.spokes(
            Offset(r.left + r.width * 0.2, r.top + r.height * 0.72),
            r.width * 0.15,
            phase,
          );
        },
        color: accent,
        width: 3,
        start: 0.6,
      ),
      LineStroke(
        build: (s, phase) {
          final r = box(s, 0.2, 0.4, 0.6, 0.32);
          return LineArtShapes.spokes(
            Offset(r.left + r.width * 0.8, r.top + r.height * 0.72),
            r.width * 0.15,
            phase,
          );
        },
        color: accent,
        width: 3,
        start: 0.6,
      ),
      LineStroke(
        build: (s, _) => Path()
          ..moveTo(0, s.height * 0.86)
          ..cubicTo(
            s.width * 0.3,
            s.height * 0.8,
            s.width * 0.6,
            s.height * 0.94,
            s.width,
            s.height * 0.86,
          ),
        color: accent,
        width: 4,
        dash: true,
        start: 0.3,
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
