import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../domain/entities/recharge/online_recharge.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/recharge_bloc.dart';
import '../bloc/recharge_event.dart';
import '../bloc/recharge_status.dart';

/// Paiement dans l'application : montant, opérateur, bouton de paiement.
class RechargeOnlineForm extends HookWidget {
  /// Crée le formulaire.
  const RechargeOnlineForm({required this.online, super.key});

  /// Montants et opérateurs acceptés.
  final OnlineRecharge online;

  static const List<int> _usualAmounts = [2000, 5000, 10000, 20000];
  static final RegExp _notDigits = RegExp(r'\D');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RechargeBloc>();
    final state = context.watch<RechargeBloc>().state;
    final controller = useTextEditingController(
      text: state.amount?.toString() ?? '',
    );
    final amount = state.amount;
    final message = switch (state.status) {
      RechargeStatus.declined => l10n.rechargeDeclined,
      RechargeStatus.unconfirmed => l10n.rechargeUnconfirmed,
      RechargeStatus.failure => switch (state.failure) {
        ServerFailure() => l10n.rechargeUnavailable,
        final failure? => failure.localized(l10n),
        null => null,
      },
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.rechargeOnlineTitle, style: context.text.title),
        const SizedBox(height: AppSpacing.s3),
        AppTextField(
          label: l10n.rechargeAmountLabel,
          controller: controller,
          enabled: state.status != RechargeStatus.starting,
          keyboardType: TextInputType.number,
          errorText: state.isAmountRefused
              ? l10n.rechargeAmountRange(
                  formatFcfa(online.minimum),
                  formatFcfa(online.maximum),
                )
              : null,
          onChanged: (value) => bloc.add(
            RechargeAmountChanged(
              int.tryParse(value.replaceAll(_notDigits, '')),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final value in _usualAmounts.where(online.accepts))
              AppChoiceChip(
                label: l10n.rechargeAmount(formatFcfa(value)),
                selected: amount == value,
                onPressed: () {
                  controller.text = '$value';
                  bloc.add(RechargeAmountChanged(value));
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          l10n.rechargeMethodLabel.toUpperCase(),
          style: context.text.caption,
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final method in online.methods)
              AppChoiceChip(
                label: method.label,
                selected: state.methodId == method.id,
                onPressed: () => bloc.add(RechargeMethodSelected(method.id)),
              ),
          ],
        ),
        if (message != null) ...[
          const SizedBox(height: AppSpacing.s3),
          Text(
            message,
            style: context.text.bodySm.copyWith(color: context.tokens.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        AppButton(
          label: amount == null
              ? l10n.rechargePayEmpty
              : l10n.rechargePay(formatFcfa(amount)),
          isLoading: state.status == RechargeStatus.starting,
          onPressed: state.canPay || state.status == RechargeStatus.starting
              ? () => bloc.add(const RechargeSubmitted())
              : null,
        ),
      ],
    );
  }
}
