import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Recharge confirmée.
class RechargeSuccess extends StatelessWidget {
  /// Crée la vue.
  const RechargeSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.rechargeSuccessTitle, style: context.text.heading),
        const SizedBox(height: AppSpacing.s2),
        Text(l10n.rechargeSuccessNote, style: context.text.bodySm),
        const SizedBox(height: AppSpacing.s5),
        AppButton(
          label: l10n.rechargeClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
