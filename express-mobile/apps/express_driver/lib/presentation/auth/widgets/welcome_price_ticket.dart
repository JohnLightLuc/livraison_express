import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Ticket d'illustration : « Offre du client 1 200 FCFA ».
class WelcomePriceTicket extends StatelessWidget {
  /// Crée le ticket.
  const WelcomePriceTicket({super.key});

  static const int _price = 1200;
  static const double _width = 236;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final price = '${formatFcfa(_price)} ${l10n.currencyFcfa}';
    return Container(
      width: _width,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: tokens.onHero,
        borderRadius: AppRadii.xl,
        boxShadow: [
          BoxShadow(
            color: tokens.scrim,
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.welcomeTicketPriceLabel.toUpperCase(),
            style: context.text.caption.copyWith(
              color: tokens.hero.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(price, style: context.text.display.copyWith(color: tokens.hero)),
        ],
      ),
    );
  }
}
