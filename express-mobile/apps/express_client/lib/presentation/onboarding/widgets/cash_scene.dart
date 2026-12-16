import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 4 : paiement en espèces au livreur.
class CashScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const CashScene({required this.delta, super.key});

  /// Écart de la page au centre (`index - page`).
  final double delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        AppParallaxLayer(
          delta: delta,
          depth: 0.3,
          child: const SizedBox.expand(child: AppSceneCoins()),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: 0,
          child: Center(
            child: AppFloating(
              child: AppIllustration(
                kind: AppIllustrationKind.success,
                label: l10n.sceneCash,
                width: 230,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.4,
          child: Align(
            alignment: const Alignment(0.85, 0.7),
            child: AppFloating(
              phase: 0.5,
              child: AppSceneCard(
                caption: l10n.sceneCash,
                value: '${formatFcfa(1500)} ${l10n.currencyFcfa}',
                icon: AppIcons.wallet,
                highlight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
