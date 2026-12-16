import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 2 : le prix du client et les offres des livreurs qui s'échangent.
class PriceScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const PriceScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(int amount) => '${formatFcfa(amount)} ${l10n.currencyFcfa}';
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.35,
          child: const Align(
            alignment: Alignment.topCenter,
            child: SizedBox(height: 260, child: AppSceneCoins()),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.15,
          child: Align(
            alignment: const Alignment(-0.85, -0.55),
            child: AppFloating(
              angle: -0.06,
              child: AppSceneCard(
                caption: l10n.sceneYourPrice,
                value: money(1500),
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.4,
          child: Align(
            alignment: const Alignment(0.9, -0.05),
            child: AppFloating(
              angle: 0.05,
              phase: 0.4,
              child: AppSceneCard(
                caption: l10n.sceneCounterOffer,
                value: money(1750),
                highlight: true,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.25,
          child: Align(
            alignment: const Alignment(-0.6, 0.7),
            child: AppFloating(
              phase: 0.8,
              child: AppSceneCard(
                caption: l10n.sceneAccepted,
                value: money(1650),
                icon: AppIcons.checkCircle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
