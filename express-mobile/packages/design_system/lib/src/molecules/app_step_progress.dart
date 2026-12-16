import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// Barres de progression d'un parcours en étapes ; la barre active se remplit en douceur.
class AppStepProgress extends StatelessWidget {
  /// Crée la progression (étapes numérotées à partir de 1).
  const AppStepProgress({
    required this.current,
    required this.total,
    super.key,
  });

  /// Étape courante (1 à [total]).
  final int current;

  /// Nombre d'étapes.
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      children: [
        for (var i = 1; i <= total; i++) ...[
          if (i > 1) const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadii.pill,
              child: SizedBox(
                height: 5,
                child: Stack(
                  children: [
                    ColoredBox(
                      color: tokens.surface300,
                      child: const SizedBox.expand(),
                    ),
                    AnimatedFractionallySizedBox(
                      duration: context.motion(AppDurations.slow),
                      curve: AppCurves.emphasized,
                      alignment: Alignment.centerLeft,
                      widthFactor: i <= current ? 1 : 0,
                      child: ColoredBox(
                        color: tokens.priceInk,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
