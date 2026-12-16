import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// Pastille de choix : couleurs animées entre état normal et sélectionné.
class AppChoiceChip extends StatelessWidget {
  /// Crée une pastille de choix.
  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  /// Libellé.
  final String label;

  /// Sélection courante.
  final bool selected;

  /// Appelé au tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      selected: selected,
      child: AppPressable(
        onPressed: onPressed,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          decoration: BoxDecoration(
            color: selected ? tokens.ink : Colors.transparent,
            borderRadius: AppRadii.pill,
            border: Border.all(
              color: selected ? tokens.ink : tokens.lineStrong,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: context.text.label.copyWith(
              color: selected ? tokens.surface100 : tokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}
