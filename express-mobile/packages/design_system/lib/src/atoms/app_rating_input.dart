import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_sizes.dart';
import 'app_icons.dart';
import 'app_pressable.dart';

/// Note de 1 à [max] étoiles, choisie d'un tap.
class AppRatingInput extends StatelessWidget {
  /// Crée la note ; [value] vaut 0 tant que rien n'est choisi.
  const AppRatingInput({
    required this.value,
    required this.onChanged,
    required this.starLabel,
    this.max = 5,
    super.key,
  });

  /// Note choisie (0 : aucune).
  final int value;

  /// Appelé avec la note touchée ; `null` rend la note non modifiable.
  final ValueChanged<int>? onChanged;

  /// Libellé d'accessibilité de chaque étoile (reçoit son rang).
  final String Function(int score) starLabel;

  /// Nombre d'étoiles.
  final int max;

  static const double _star = 40;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final change = onChanged;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var score = 1; score <= max; score++)
          AppPressable(
            onPressed: change == null ? null : () => change(score),
            semanticLabel: starLabel(score),
            pressedScale: 0.85,
            child: SizedBox.square(
              dimension: AppSizes.tapMin,
              child: AnimatedScale(
                duration: context.motion(AppDurations.fast),
                curve: AppCurves.emphasized,
                scale: score <= value ? 1 : 0.9,
                child: Icon(
                  AppIcons.star,
                  size: _star,
                  color: score <= value ? tokens.accent : tokens.lineStrong,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
