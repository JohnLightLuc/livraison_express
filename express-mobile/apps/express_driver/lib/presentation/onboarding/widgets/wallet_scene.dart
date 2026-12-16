import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Scène 3 : espèces encaissées, frais déduits du crédit prépayé.
class WalletScene extends StatelessWidget {
  /// Crée la scène ; [delta] est l'écart de la page au centre (parallaxe).
  const WalletScene({required this.delta, super.key});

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
                kind: AppIllustrationKind.earnings,
                label: l10n.earningsBalanceLabel,
                width: 240,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.3,
          child: Align(
            alignment: const Alignment(-0.9, -0.55),
            child: AppFloating(
              phase: 0.2,
              child: AppSceneCard(
                caption: l10n.sceneFees,
                value: '- ${formatFcfa(200)} ${l10n.currencyFcfa}',
                icon: AppIcons.wallet,
              ),
            ),
          ),
        ),
        AppParallaxLayer(
          delta: delta,
          depth: -0.5,
          child: Align(
            alignment: const Alignment(0.9, 0.6),
            child: AppFloating(
              phase: 0.6,
              child: AppSceneCard(
                caption: l10n.sceneNetGain,
                value: '${formatFcfa(1900)} ${l10n.currencyFcfa}',
                highlight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
