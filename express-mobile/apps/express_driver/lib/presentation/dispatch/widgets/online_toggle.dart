import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Pastille en verre « En ligne / Hors ligne » : un appui change la disponibilité.
class OnlineToggle extends StatelessWidget {
  /// Crée la pastille ; [enabled] est faux pendant une course.
  const OnlineToggle({
    required this.online,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  /// Vrai si le livreur est en ligne.
  final bool online;

  /// Vrai si le changement est permis.
  final bool enabled;

  /// Appelé avec la nouvelle disponibilité.
  final ValueChanged<bool> onChanged;

  static const double _dot = 12;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final label = online ? l10n.onlineLabel : l10n.offlineLabel;
    return AppPressable(
      onPressed: enabled ? () => onChanged(!online) : null,
      semanticLabel: label,
      child: AppGlass(
        overMap: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: context.motion(AppDurations.base),
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: online ? tokens.brand : tokens.lineStrong,
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Text(label, style: context.text.label),
            const SizedBox(width: AppSpacing.s2),
            Icon(
              AppIcons.power,
              size: AppSizes.icon * 0.8,
              color: tokens.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
