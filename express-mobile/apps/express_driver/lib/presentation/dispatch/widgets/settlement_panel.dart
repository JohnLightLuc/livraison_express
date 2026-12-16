import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/dispatch_bloc.dart';
import '../bloc/dispatch_event.dart';
import '../bloc/dispatch_state.dart';
import 'settlement_row.dart';

/// Décompte de la course livrée : espèces, frais déduits du crédit, gain net.
class SettlementPanel extends StatelessWidget {
  /// Crée le panneau.
  const SettlementPanel({required this.state, super.key});

  /// État courant (la course est livrée).
  final DispatchState state;

  static const double _illustrationWidth = 100;

  @override
  Widget build(BuildContext context) {
    final settlement = state.settlement;
    if (settlement == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    String money(int v) => '${formatFcfa(v)} ${l10n.currencyFcfa}';
    return AppGlass(
      overMap: true,
      borderRadius: AppRadii.sheet,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIllustration(
                kind: AppIllustrationKind.success,
                label: l10n.settlementTitle,
                width: _illustrationWidth,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(l10n.settlementTitle, style: context.text.display),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          SettlementRow(
            label: l10n.settlementCash,
            value: money(settlement.cashCollected),
          ),
          SettlementRow(
            label: l10n.settlementFee,
            value: '- ${money(settlement.commission)}',
          ),
          SettlementRow(
            label: l10n.settlementNet,
            value: money(settlement.netEarnings),
            emphasis: true,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: l10n.settlementFinish,
            onPressed: () =>
                context.read<DispatchBloc>().add(const DispatchJobFinished()),
          ),
        ],
      ),
    );
  }
}
