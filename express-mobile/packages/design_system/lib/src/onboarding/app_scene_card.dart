import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// Carte d'information flottante d'une scène (prix, étiquette, offre).
class AppSceneCard extends StatelessWidget {
  /// Crée la carte ; [highlight] la teinte en or.
  const AppSceneCard({
    required this.caption,
    required this.value,
    this.icon,
    this.highlight = false,
    super.key,
  });

  /// Petite légende au-dessus de la valeur.
  final String caption;

  /// Valeur affichée en grand.
  final String value;

  /// Icône facultative à gauche.
  final IconData? icon;

  /// Vrai pour une carte dorée.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final background = highlight ? tokens.accent : tokens.surface200;
    final ink = highlight ? tokens.onAccent : tokens.ink;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.lg,
        border: highlight ? null : Border.all(color: tokens.line),
        boxShadow: [
          BoxShadow(
            color: tokens.scrim.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: ink, size: 22),
              const SizedBox(width: AppSpacing.s3),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption.toUpperCase(),
                  style: context.text.caption.copyWith(
                    color: ink.withValues(alpha: 0.65),
                  ),
                ),
                Text(value, style: context.text.heading.copyWith(color: ink)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
