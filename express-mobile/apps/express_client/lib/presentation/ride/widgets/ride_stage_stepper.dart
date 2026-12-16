import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/ride/ride_stage.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/ride_stage_label_x.dart';

/// Frise des 4 étapes d'une course ; les étapes atteintes se remplissent.
class RideStageStepper extends StatelessWidget {
  /// Crée la frise.
  const RideStageStepper({required this.stage, super.key});

  /// Étape courante.
  final RideStage stage;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return Row(
      children: [
        for (final s in RideStage.values)
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: context.motion(AppDurations.base),
                  curve: AppCurves.emphasized,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
                  decoration: BoxDecoration(
                    color: s.index <= stage.index
                        ? tokens.brand
                        : tokens.surface300,
                    borderRadius: AppRadii.pill,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  s.step(l10n),
                  style: context.text.caption.copyWith(
                    color: s.index <= stage.index
                        ? tokens.ink
                        : tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
