import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Panneau bas : la recharge se fait en agence, avec le code livreur.
class RechargeSheet extends StatelessWidget {
  /// Crée le panneau ; [agencyCode] est le code à donner à l'agence.
  const RechargeSheet({required this.agencyCode, super.key});

  /// Code livreur à donner à l'agence (absent tant que le compte n'en a pas).
  final String? agencyCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = agencyCode;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.rechargeAgencyTitle, style: context.text.heading),
            const SizedBox(height: AppSpacing.s2),
            Text(l10n.rechargeAgencyNote, style: context.text.bodySm),
            if (code != null) ...[
              const SizedBox(height: AppSpacing.s4),
              Text(
                l10n.rechargeAgencyCodeLabel.toUpperCase(),
                style: context.text.caption,
              ),
              const SizedBox(height: AppSpacing.s1),
              SelectableText(code, style: context.text.display),
            ],
            const SizedBox(height: AppSpacing.s3),
          ],
        ),
      ),
    );
  }
}
