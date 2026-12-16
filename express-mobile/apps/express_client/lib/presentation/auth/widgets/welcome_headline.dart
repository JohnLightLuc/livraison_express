import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Accroche de l'écran d'accueil : deux lignes, la seconde en or.
class WelcomeHeadline extends StatelessWidget {
  /// Crée l'accroche.
  const WelcomeHeadline({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final style = context.text.hero.copyWith(color: tokens.onHero);
    return AppStaggerColumn(
      startDelay: AppDurations.base,
      children: [
        Text(
          l10n.welcomeEyebrow.toUpperCase(),
          style: context.text.caption.copyWith(color: tokens.heroLattice),
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(l10n.welcomeHeadlineLine1, style: style),
        Text(
          l10n.welcomeHeadlineLine2,
          style: style.copyWith(color: tokens.accent),
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(
          l10n.welcomeBody,
          style: context.text.bodyMuted.copyWith(color: tokens.onHeroMuted),
        ),
      ],
    );
  }
}
