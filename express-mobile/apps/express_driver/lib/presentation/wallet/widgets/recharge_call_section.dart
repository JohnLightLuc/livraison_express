import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/recharge/deposit_number.dart';
import '../../../domain/entities/support/support_channel.dart';
import '../../../l10n/l10n_x.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';

/// Recharge par appel : dépôt Mobile Money, puis code livreur donné au téléphone.
class RechargeCallSection extends StatelessWidget {
  /// Crée la section.
  const RechargeCallSection({
    required this.driverCode,
    required this.depositNumbers,
    super.key,
  });

  /// Code livreur.
  final String? driverCode;

  /// Numéros sur lesquels déposer ; vide si Express les donne au téléphone.
  final List<DepositNumber> depositNumbers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = driverCode;
    final support = context.watch<SupportBloc>().state;
    final phone = support.contacts?.phone;
    final hours = support.contacts?.hours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.rechargeCallTitle, style: context.text.title),
        const SizedBox(height: AppSpacing.s2),
        Text(
          depositNumbers.isEmpty
              ? l10n.rechargeCallNote
              : l10n.rechargeDepositNote,
          style: context.text.bodySm,
        ),
        for (final deposit in depositNumbers) ...[
          const SizedBox(height: AppSpacing.s3),
          Text(deposit.label.toUpperCase(), style: context.text.caption),
          SelectableText(
            displayCiPhone(deposit.number),
            style: context.text.title,
          ),
        ],
        if (code != null) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.rechargeCodeLabel.toUpperCase(),
            style: context.text.caption,
          ),
          SelectableText(code, style: context.text.display),
        ],
        const SizedBox(height: AppSpacing.s4),
        if (phone == null)
          Text(l10n.rechargePhoneMissing, style: context.text.bodySm)
        else ...[
          AppButton(
            label: l10n.rechargeCall(displayCiPhone(phone)),
            leading: AppIcons.phone,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.read<SupportBloc>().add(
              const SupportChannelOpened(SupportChannel.phone),
            ),
          ),
          if (hours != null) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(hours, style: context.text.bodySm),
          ],
        ],
      ],
    );
  }
}
