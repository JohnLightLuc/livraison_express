import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../widgets/welcome_headline.dart';
import '../widgets/welcome_tickets.dart';
import 'phone_page.dart';

/// Écran d'accueil : promesse de la négociation du prix et entrée dans le parcours.
class WelcomePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/welcome';

  /// Crée l'écran.
  const WelcomePage({super.key});

  static const double _latticeHeight = 190;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return AppSystemOverlay(
      onDark: true,
      child: Scaffold(
        backgroundColor: tokens.hero,
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _latticeHeight,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tokens.hero.withValues(alpha: 0), tokens.hero],
                    stops: const [0.35, 1],
                  ),
                ),
                child: AppLattice(
                  color: tokens.heroLattice.withValues(alpha: 0.34),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.s8 * 2),
                    const WelcomeHeadline(),
                    const SizedBox(height: AppSpacing.s6),
                    const WelcomeTickets(),
                    const Spacer(),
                    AppFadeSlideIn(
                      delay: AppDurations.slow + AppDurations.stagger * 4,
                      child: AppButton(
                        label: l10n.welcomeStart,
                        variant: AppButtonVariant.accent,
                        onPressed: () => context.push(PhonePage.path),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    AppFadeSlideIn(
                      delay: AppDurations.slow + AppDurations.stagger * 5,
                      child: AppButton(
                        label: l10n.welcomeHaveAccount,
                        variant: AppButtonVariant.ghostOnHero,
                        onPressed: () => context.push(PhonePage.path),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
