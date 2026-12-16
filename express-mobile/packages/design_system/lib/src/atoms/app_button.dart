import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';
import 'app_button_variant.dart';
import 'app_pressable.dart';
import 'app_spinner.dart';

/// Bouton principal d'Express : retour d'échelle, état de chargement animé.
class AppButton extends StatelessWidget {
  /// Crée un bouton. [onPressed] `null` le désactive.
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expanded = true,
    this.leading,
    super.key,
  });

  /// Libellé.
  final String label;

  /// Action ; `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// Variante visuelle.
  final AppButtonVariant variant;

  /// Affiche un spinner et bloque les appuis.
  final bool isLoading;

  /// Occupe toute la largeur disponible.
  final bool expanded;

  /// Icône optionnelle avant le libellé.
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (tokens.brand, tokens.onBrand),
      AppButtonVariant.accent => (tokens.accent, tokens.onAccent),
      AppButtonVariant.secondary => (tokens.surface300, tokens.ink),
      AppButtonVariant.ghost => (Colors.transparent, tokens.inkMuted),
      AppButtonVariant.ghostOnHero => (Colors.transparent, tokens.onHeroMuted),
    };
    final enabled = onPressed != null && !isLoading;
    final active = onPressed != null;
    return AppPressable(
      onPressed: enabled ? onPressed : null,
      semanticLabel: label,
      child: AnimatedOpacity(
        opacity: active ? 1 : 0.38,
        duration: context.motion(AppDurations.fast),
        child: AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          height: AppSizes.button,
          width: expanded ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadii.xl,
          ),
          child: Center(
            widthFactor: expanded ? null : 1,
            child: AnimatedSwitcher(
              duration: context.motion(AppDurations.fast),
              switchInCurve: AppCurves.emphasized,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: isLoading
                  ? AppSpinner(
                      key: const ValueKey('loading'),
                      color: foreground,
                    )
                  : Row(
                      key: const ValueKey('label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (leading != null) ...[
                          Icon(leading, size: AppSizes.icon, color: foreground),
                          const SizedBox(width: AppSpacing.s2),
                        ],
                        Text(
                          label,
                          style: context.text.title.copyWith(color: foreground),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
