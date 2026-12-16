import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 1 : départ, destination et trajet au-dessus de la ville.
class OrderScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const OrderScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.5,
          child: const Align(
            alignment: Alignment(0.75, -0.8),
            child: AppSceneSun(),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0.3,
          child: const Align(
            alignment: Alignment.bottomCenter,
            child: AppSceneSkyline(),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0.1,
          child: const Padding(
            padding: EdgeInsets.fromLTRB(28, 28, 28, 56),
            child: AppSceneRoute(),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.25,
          child: Align(
            alignment: const Alignment(-0.9, -0.6),
            child: AppFloating(
              child: AppSceneCard(
                caption: l10n.sceneDeparture,
                value: l10n.sceneMyPosition,
                icon: AppIcons.locate,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.45,
          child: Align(
            alignment: const Alignment(0.9, 0.2),
            child: AppFloating(
              phase: 0.5,
              child: AppSceneCard(
                caption: l10n.sceneDestination,
                value: l10n.scenePlateau,
                icon: AppIcons.flag,
                highlight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
