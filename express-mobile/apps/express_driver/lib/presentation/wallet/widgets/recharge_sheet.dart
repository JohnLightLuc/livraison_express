import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Panneau bas : choix du montant de recharge.
class RechargeSheet extends StatelessWidget {
  /// Crée le panneau.
  const RechargeSheet({required this.onAmount, this.agencyCode, super.key});

  /// Appelé avec le montant choisi, en FCFA.
  final ValueChanged<int> onAmount;

  /// Code livreur à donner à l'agence : si renseigné, la recharge se fait en agence.
  final String? agencyCode;

  /// Montants proposés, en FCFA.
  static const List<int> amounts = [1000, 2000, 5000, 10000];

  double _buttonWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width -
          AppSpacing.gutter * 2 -
          AppSpacing.s2) /
      2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = agencyCode;
    if (code != null) {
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
              const SizedBox(height: AppSpacing.s4),
              Text(
                l10n.rechargeAgencyCodeLabel.toUpperCase(),
                style: context.text.caption,
              ),
              const SizedBox(height: AppSpacing.s1),
              SelectableText(code, style: context.text.display),
              const SizedBox(height: AppSpacing.s3),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.rechargeTitle, style: context.text.heading),
            const SizedBox(height: AppSpacing.s2),
            Text(l10n.rechargeNote, style: context.text.bodySm),
            const SizedBox(height: AppSpacing.s4),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                for (final amount in amounts)
                  SizedBox(
                    width: _buttonWidth(context),
                    child: AppButton(
                      label: l10n.rechargeSigned(formatFcfa(amount)),
                      variant: AppButtonVariant.secondary,
                      onPressed: () => onAmount(amount),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
        ),
      ),
    );
  }
}
