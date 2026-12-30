import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../wallet/bloc/recharge_bloc.dart';
import '../../wallet/bloc/recharge_event.dart';
import '../../wallet/bloc/recharge_state.dart';
import '../../wallet/bloc/recharge_status.dart';
import '../../wallet/bloc/wallet_bloc.dart';
import '../../wallet/bloc/wallet_event.dart';
import '../../wallet/bloc/wallet_state.dart';
import '../../wallet/bloc/wallet_status.dart';
import '../../wallet/widgets/recharge_sheet.dart';
import '../../wallet/widgets/wallet_balance_card.dart';
import '../../wallet/widgets/wallet_transaction_tile.dart';

/// Gains : crédit prépayé, activité du jour, historique et recharge.
class EarningsPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/earnings';

  /// Crée l'écran.
  const EarningsPage({super.key});

  static const Duration _refreshMax = Duration(seconds: 3);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.tokens.surface100,
      body: SafeArea(
        child: BlocListener<RechargeBloc, RechargeState>(
          listenWhen: (p, n) =>
              p.status != n.status && n.status == RechargeStatus.succeeded,
          listener: (context, state) {
            AppHaptics.confirm();
            context.read<WalletBloc>().add(const WalletStarted());
          },
          child: BlocConsumer<WalletBloc, WalletState>(
            listenWhen: (p, n) => p.status != n.status,
            listener: (context, state) {
              if (state.status == WalletStatus.failure &&
                  state.failure != null) {
                AppHaptics.error();
                showAppToast(
                  context,
                  state.failure!.localized(l10n),
                  tone: AppToastTone.error,
                );
              }
            },
            builder: (context, state) {
              final wallet = state.wallet;
              final driverCode = context.select(
                (SessionBloc b) => b.state.account?.agencyCode,
              );
              final bloc = context.read<WalletBloc>();
              return RefreshIndicator(
                color: context.tokens.brand,
                // Relit le portefeuille ; l'indicateur s'arrête à la réponse.
                onRefresh: () {
                  bloc.add(const WalletStarted());
                  return Future.any([
                    bloc.stream.first,
                    Future<void>.delayed(_refreshMax),
                  ]);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.s5,
                    AppSpacing.gutter,
                    AppSpacing.s8 * 3,
                  ),
                  children: [
                    Text(l10n.earningsTitle, style: context.text.display),
                    const SizedBox(height: AppSpacing.s5),
                    if (wallet != null) ...[
                      WalletBalanceCard(wallet: wallet),
                      const SizedBox(height: AppSpacing.s4),
                      AppButton(
                        label: l10n.earningsRecharge,
                        onPressed: () {
                          final recharge = context.read<RechargeBloc>()
                            ..add(const RechargeStarted());
                          context.read<SupportBloc>().add(
                            const SupportStarted(),
                          );
                          showModalBottomSheet<void>(
                            context: context,
                            showDragHandle: true,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => BlocProvider<RechargeBloc>.value(
                              value: recharge,
                              child: RechargeSheet(driverCode: driverCode),
                            ),
                          );
                        },
                      ),
                      if (wallet.transactions.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s5),
                        Text(
                          l10n.earningsHistory.toUpperCase(),
                          style: context.text.caption,
                        ),
                        for (final t in wallet.transactions)
                          WalletTransactionTile(transaction: t),
                      ],
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
