import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 3 : le livreur arrive, suivi sur la carte.
class TrackScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const TrackScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.4,
          child: const Align(
            alignment: Alignment.bottomCenter,
            child: AppSceneSkyline(height: 120),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0.05,
          child: const Padding(
            padding: EdgeInsets.fromLTRB(28, 28, 28, 40),
            child: AppSceneRoute(),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.3,
          child: Align(
            alignment: const Alignment(0.9, -0.7),
            child: AppFloating(
              child: AppSceneCard(
                caption: l10n.sceneEta,
                value: l10n.sceneEtaValue,
                icon: AppIcons.clock,
                highlight: true,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.2,
          child: Align(
            alignment: const Alignment(-0.8, 0.45),
            child: AppFloating(
              phase: 0.3,
              child: AppVehicleIllustration(
                kind: AppVehicleKind.moto,
                label: l10n.vehicleMoto,
                width: 120,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
