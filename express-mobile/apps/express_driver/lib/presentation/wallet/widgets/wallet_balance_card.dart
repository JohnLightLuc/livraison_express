import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/job/wallet.dart';
import '../../../l10n/l10n_x.dart';

/// Carte du crédit disponible et de l'activité du jour.
class WalletBalanceCard extends StatelessWidget {
  /// Crée la carte.
  const WalletBalanceCard({required this.wallet, super.key});

  /// Portefeuille affiché.
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final balance = '${formatFcfa(wallet.balance)} ${l10n.currencyFcfa}';
    final earned = l10n.earningsTodayNet(formatFcfa(wallet.todayEarnings));
    final deliveries = l10n.earningsDeliveries(wallet.todayDeliveries);
    final activity = '$earned · $deliveries';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(color: tokens.hero, borderRadius: AppRadii.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.earningsBalanceLabel.toUpperCase(),
            style: context.text.caption.copyWith(color: tokens.heroLattice),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            balance,
            style: context.text.display.copyWith(color: tokens.onHero),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.earningsToday.toUpperCase(),
            style: context.text.caption.copyWith(color: tokens.onHeroMuted),
          ),
          Text(
            activity,
            style: context.text.body.copyWith(color: tokens.onHero),
          ),
        ],
      ),
    );
  }
}
