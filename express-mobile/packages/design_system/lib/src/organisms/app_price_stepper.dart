import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../atoms/app_icons.dart';
import '../atoms/app_round_button.dart';
import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';

/// Prix avec boutons − et + : utilisé pour proposer un prix (client) ou une contre-offre (livreur).
class AppPriceStepper extends StatelessWidget {
  /// Crée le sélecteur ; les boutons se désactivent aux bornes [min] et [max].
  const AppPriceStepper({
    required this.price,
    required this.min,
    required this.max,
    required this.currency,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onStep,
    super.key,
  });

  /// Prix affiché, en FCFA.
  final int price;

  /// Borne basse.
  final int min;

  /// Borne haute.
  final int max;

  /// Devise affichée après le montant.
  final String currency;

  /// Libellé d'accessibilité du bouton −.
  final String decreaseLabel;

  /// Libellé d'accessibilité du bouton +.
  final String increaseLabel;

  /// Appelé avec -1 ou +1.
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final label = '${formatFcfa(price)} $currency';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppRoundButton(
          icon: AppIcons.minus,
          semanticLabel: decreaseLabel,
          onPressed: price > min ? () => onStep(-1) : null,
        ),
        AnimatedSwitcher(
          duration: context.motion(AppDurations.fast),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: Text(
            label,
            key: ValueKey(price),
            style: context.text.display.copyWith(
              color: context.tokens.priceInk,
            ),
          ),
        ),
        AppRoundButton(
          icon: AppIcons.plus,
          semanticLabel: increaseLabel,
          onPressed: price < max ? () => onStep(1) : null,
        ),
      ],
    );
  }
}
