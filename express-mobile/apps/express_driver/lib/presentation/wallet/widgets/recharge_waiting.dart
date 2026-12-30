import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/recharge_bloc.dart';
import '../bloc/recharge_event.dart';

/// Attente du résultat pendant que le livreur paie chez son opérateur.
class RechargeWaiting extends StatelessWidget {
  /// Crée la vue.
  const RechargeWaiting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.rechargeWaitingTitle, style: context.text.heading),
        const SizedBox(height: AppSpacing.s2),
        Text(l10n.rechargeWaitingNote, style: context.text.bodySm),
        const SizedBox(height: AppSpacing.s5),
        Center(child: AppSpinner(color: context.tokens.brand)),
        const SizedBox(height: AppSpacing.s5),
        AppButton(
          label: l10n.rechargeAbandon,
          variant: AppButtonVariant.ghost,
          onPressed: () =>
              context.read<RechargeBloc>().add(const RechargeAbandoned()),
        ),
      ],
    );
  }
}
