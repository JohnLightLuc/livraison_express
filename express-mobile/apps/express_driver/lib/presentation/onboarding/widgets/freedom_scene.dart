import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 4 : le livreur choisit ses courses et ses horaires.
class FreedomScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const FreedomScene({required this.delta, super.key});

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
            alignment: Alignment(-0.7, -0.7),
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
          depth: -0.1,
          child: Align(
            alignment: const Alignment(0, 0.5),
            child: AppFloating(
              distance: 5,
              child: AppVehicleIllustration(
                kind: AppVehicleKind.moto,
                label: l10n.vehicleMoto,
                width: 220,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.4,
          child: Align(
            alignment: const Alignment(0.9, -0.45),
            child: AppFloating(
              phase: 0.4,
              child: AppSceneCard(
                caption: l10n.sceneYourChoice,
                value: l10n.sceneYourChoiceValue,
                icon: AppIcons.power,
                highlight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
