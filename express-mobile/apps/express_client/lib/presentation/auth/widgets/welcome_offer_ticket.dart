import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Ticket d'illustration : « Kouassi accepte · Il arrive en 4 min ».
class WelcomeOfferTicket extends StatelessWidget {
  /// Crée le ticket.
  const WelcomeOfferTicket({super.key});

  static const String _driverName = 'Kouassi';
  static const int _minutes = 4;
  static const double _width = 214;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return Container(
      width: _width,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: tokens.accent,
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
            l10n.welcomeTicketOfferLabel(_driverName).toUpperCase(),
            style: context.text.caption.copyWith(
              color: tokens.onAccent.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            l10n.welcomeTicketOfferValue(_minutes),
            style: context.text.heading.copyWith(color: tokens.onAccent),
          ),
        ],
      ),
    );
  }
}
