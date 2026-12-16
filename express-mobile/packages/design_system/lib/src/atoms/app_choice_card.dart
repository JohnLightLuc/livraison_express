import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// Carte de choix : illustration en haut, libellé dessous, contour animé quand elle est choisie.
class AppChoiceCard extends StatelessWidget {
  /// Crée une carte de choix.
  const AppChoiceCard({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.illustration,
    this.caption,
    super.key,
  });

  /// Libellé.
  final String label;

  /// Sélection courante.
  final bool selected;

  /// Appelé au tap.
  final VoidCallback onPressed;

  /// Illustration affichée au-dessus du libellé.
  final Widget illustration;

  /// Ligne secondaire sous le libellé (délai, écart de prix…).
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AppPressable(
        onPressed: onPressed,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.s3,
            horizontal: AppSpacing.s1,
          ),
          decoration: BoxDecoration(
            color: selected ? tokens.brandTint : tokens.surface200,
            borderRadius: AppRadii.lg,
            border: Border.all(
              color: selected ? tokens.brand : tokens.line,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration,
              const SizedBox(height: AppSpacing.s1),
              Text(label, style: context.text.label),
              if (caption != null) Text(caption!, style: context.text.bodySm),
            ],
          ),
        ),
      ),
    );
  }
}
