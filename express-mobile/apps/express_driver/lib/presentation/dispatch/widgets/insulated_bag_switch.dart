import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Interrupteur « J'ai un sac isotherme », réglé avant de passer en ligne.
class InsulatedBagSwitch extends StatelessWidget {
  /// Crée l'interrupteur.
  const InsulatedBagSwitch({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Vrai si le livreur a un sac isotherme.
  final bool value;

  /// Appelé avec le nouveau choix.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dispatchInsulatedBag, style: context.text.label),
                Text(
                  l10n.dispatchInsulatedBagHint,
                  style: context.text.bodyMuted,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Switch.adaptive(
            value: value,
            activeTrackColor: context.tokens.brand,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
