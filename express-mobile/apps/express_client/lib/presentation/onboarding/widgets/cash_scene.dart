import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Scène 4 : billets, pièces et coche de paiement en espèces.
class CashScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe verticale).
  const CashScene({required this.delta, super.key});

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
        build: (s, _) => LineArtShapes.banknote(box(s, 0.22, 0.24, 0.56, 0.26)),
        color: brand,
        width: 4,
        end: 0.6,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.banknote(box(s, 0.3, 0.34, 0.56, 0.26)),
        color: brand,
        start: 0.2,
        end: 0.8,
      ),
    ];
    final highlight = <LineStroke>[
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.28, s.height * 0.74),
          s.width * 0.07,
        ),
        color: accent,
        width: 4,
        start: 0.5,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.coin(
          Offset(s.width * 0.42, s.height * 0.78),
          s.width * 0.06,
        ),
        color: accent,
        start: 0.6,
      ),
      LineStroke(
        build: (s, _) => Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(s.width * 0.72, s.height * 0.74),
              radius: s.width * 0.1,
            ),
          ),
        color: accent,
        width: 4,
        start: 0.5,
        end: 0.9,
      ),
      LineStroke(
        build: (s, _) => LineArtShapes.check(box(s, 0.67, 0.7, 0.1, 0.07)),
        color: accent,
        width: 5,
        start: 0.8,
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
