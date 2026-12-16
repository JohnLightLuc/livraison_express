import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 1 : radar de courses autour du livreur.
class RadarScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const RadarScene({required this.delta, super.key});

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
            alignment: Alignment(0.8, -0.85),
            child: AppSceneSun(size: 90),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0.3,
          child: const Align(
            alignment: Alignment.bottomCenter,
            child: AppSceneSkyline(height: 130),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0.05,
          child: Center(
            child: AppSceneRadar(
              size: 300,
              child: AppVehicleIllustration(
                kind: AppVehicleKind.moto,
                label: l10n.vehicleMoto,
                width: 96,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.3,
          child: Align(
            alignment: const Alignment(-0.9, -0.65),
            child: AppFloating(
              child: AppSceneCard(
                caption: l10n.sceneNewRide,
                value: l10n.sceneRouteAngrePlateau,
                icon: AppIcons.mapPin,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.5,
          child: Align(
            alignment: const Alignment(0.9, 0.55),
            child: AppFloating(
              phase: 0.5,
              child: AppSceneCard(
                caption: l10n.sceneNewRide,
                value: l10n.sceneRouteRivieraMarcory,
                icon: AppIcons.mapPin,
                highlight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
