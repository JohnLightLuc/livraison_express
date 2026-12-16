import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_icons.dart';
import 'app_pressable.dart';

/// Option indépendante cochable sur toute la carte, avec contrôle rond animé.
class AppCheckTile extends StatelessWidget {
  /// Crée l'option.
  const AppCheckTile({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.hint,
    super.key,
  });

  /// Intitulé.
  final String label;

  /// Texte d'aide sous l'intitulé.
  final String? hint;

  /// Vrai si l'option est cochée.
  final bool checked;

  /// Appelé avec la nouvelle valeur au tap.
  final ValueChanged<bool> onChanged;

  static const double _radio = 24;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      checked: checked,
      child: AppPressable(
        onPressed: () => onChanged(!checked),
        semanticLabel: label,
        child: AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: checked ? tokens.brandTint : tokens.surface200,
            borderRadius: AppRadii.lg,
            border: Border.all(
              color: checked ? tokens.brand : tokens.line,
              width: checked ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.text.label),
                    if (hint != null) Text(hint!, style: context.text.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              AnimatedContainer(
                duration: context.motion(AppDurations.fast),
                curve: AppCurves.standard,
                width: _radio,
                height: _radio,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: checked ? tokens.brand : Colors.transparent,
                  border: Border.all(
                    color: checked ? tokens.brand : tokens.lineStrong,
                    width: 2,
                  ),
                ),
                child: AnimatedScale(
                  duration: context.motion(AppDurations.fast),
                  curve: AppCurves.emphasized,
                  scale: checked ? 1 : 0,
                  child: Icon(
                    AppIcons.check,
                    size: _radio * 0.7,
                    color: tokens.onBrand,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
