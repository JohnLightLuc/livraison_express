import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/recharge_bloc.dart';
import '../bloc/recharge_state.dart';
import '../bloc/recharge_status.dart';
import 'recharge_call_section.dart';
import 'recharge_online_form.dart';
import 'recharge_success.dart';
import 'recharge_waiting.dart';

/// Panneau bas : recharger en payant dans l'application, ou en appelant Express.
class RechargeSheet extends StatelessWidget {
  /// Crée le panneau.
  const RechargeSheet({required this.driverCode, super.key});

  /// Code livreur à donner au téléphone (absent tant que le compte n'en a pas).
  final String? driverCode;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        AppSpacing.gutter + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: BlocBuilder<RechargeBloc, RechargeState>(
        builder: (context, state) => switch (state.status) {
          RechargeStatus.waiting => const RechargeWaiting(),
          RechargeStatus.succeeded => const RechargeSuccess(),
          _ => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.earningsRecharge, style: context.text.heading),
              const SizedBox(height: AppSpacing.s5),
              if (state.options == null &&
                  state.status == RechargeStatus.loading) ...[
                Center(child: AppSpinner(color: context.tokens.brand)),
                const SizedBox(height: AppSpacing.s5),
              ],
              if (state.options?.online case final online?) ...[
                RechargeOnlineForm(online: online),
                const SizedBox(height: AppSpacing.s6),
              ],
              RechargeCallSection(
                driverCode: driverCode,
                depositNumbers: state.options?.depositNumbers ?? const [],
              ),
            ],
          ),
        },
      ),
    ),
  );
}
