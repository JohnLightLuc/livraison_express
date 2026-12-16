import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';
import 'pending_step_row.dart';

/// Les trois étapes de la validation d'un dossier livreur.
class PendingSteps extends StatelessWidget {
  /// Crée la liste.
  const PendingSteps({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: tokens.surface200,
        borderRadius: AppRadii.lg,
        border: Border.all(color: tokens.line),
      ),
      child: Column(
        children: [
          PendingStepRow(
            label: l10n.pendingStepReceived,
            done: true,
            current: false,
          ),
          const SizedBox(height: AppSpacing.s4),
          PendingStepRow(
            label: l10n.pendingStepReview,
            done: false,
            current: true,
          ),
          const SizedBox(height: AppSpacing.s4),
          PendingStepRow(
            label: l10n.pendingStepActive,
            done: false,
            current: false,
          ),
        ],
      ),
    );
  }
}
