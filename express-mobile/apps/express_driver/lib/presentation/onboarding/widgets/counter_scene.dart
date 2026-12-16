import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 2 : contre-offre sur le prix du client.
class CounterScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const CounterScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.35,
          child: const SizedBox.expand(child: AppSceneCoins()),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.2,
          child: Align(
            alignment: const Alignment(-0.85, -0.6),
            child: AppFloating(
              angle: -0.05,
              child: AppSceneCard(
                caption: l10n.sceneClientPrice,
                value: '${formatFcfa(2000)} ${l10n.currencyFcfa}',
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IgnorePointer(
                  child: AppRoundButton(
                    icon: AppIcons.minus,
                    semanticLabel: l10n.counterDecrease,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: 12),
                AppFloating(
                  phase: 0.3,
                  child: AppSceneCard(
                    caption: l10n.sceneCounterOffer,
                    value: '${formatFcfa(2100)} ${l10n.currencyFcfa}',
                    highlight: true,
                  ),
                ),
                const SizedBox(width: 12),
                IgnorePointer(
                  child: AppRoundButton(
                    icon: AppIcons.plus,
                    semanticLabel: l10n.counterIncrease,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.45,
          child: Align(
            alignment: const Alignment(0.9, 0.7),
            child: AppFloating(
              phase: 0.7,
              child: AppSceneCard(
                caption: l10n.sceneNetGain,
                value: '${formatFcfa(1900)} ${l10n.currencyFcfa}',
                icon: AppIcons.checkCircle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
