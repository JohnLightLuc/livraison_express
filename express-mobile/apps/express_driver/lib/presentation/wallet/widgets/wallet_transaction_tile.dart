import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/job/wallet_transaction.dart';
import '../../../l10n/l10n_x.dart';

/// Ligne d'un mouvement de crédit : recharge ou frais de course.
class WalletTransactionTile extends StatelessWidget {
  /// Crée la ligne.
  const WalletTransactionTile({required this.transaction, super.key});

  /// Mouvement affiché.
  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final sign = transaction.amount >= 0 ? '+' : '-';
    final amount =
        '$sign ${formatFcfa(transaction.amount.abs())} ${l10n.currencyFcfa}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              transaction.isRecharge
                  ? l10n.earningsTxRecharge
                  : l10n.earningsTxFee,
              style: context.text.label,
            ),
          ),
          Text(
            amount,
            style: context.text.label.copyWith(
              color: transaction.isRecharge ? tokens.brand : tokens.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
