import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_icons.dart';
import 'app_status_tone.dart';

/// Pastille de statut : icône + mot, jamais la couleur seule.
class AppStatusPill extends StatelessWidget {
  /// Crée une pastille.
  const AppStatusPill({required this.label, required this.tone, super.key});

  /// Texte du statut.
  final String label;

  /// Tonalité.
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (background, foreground, icon) = switch (tone) {
      AppStatusTone.success => (tokens.brandTint, tokens.brand, AppIcons.check),
      AppStatusTone.warning => (
        tokens.accentTint,
        tokens.accentInk,
        AppIcons.clock,
      ),
      AppStatusTone.danger => (
        tokens.dangerTint,
        tokens.danger,
        AppIcons.close,
      ),
      AppStatusTone.info => (tokens.infoTint, tokens.info, AppIcons.info),
      AppStatusTone.neutral => (
        tokens.surface300,
        tokens.inkMuted,
        AppIcons.minus,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: AppRadii.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s1 + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.s1 + 2),
            Text(label, style: context.text.label.copyWith(color: foreground)),
          ],
        ),
      ),
    );
  }
}
