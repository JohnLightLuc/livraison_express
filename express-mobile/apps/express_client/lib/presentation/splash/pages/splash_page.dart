import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Écran de démarrage : affiché tant que la session n'est pas restaurée.
class SplashPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/splash';

  /// Crée l'écran.
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AppSystemOverlay(
      onDark: true,
      child: Scaffold(
        backgroundColor: tokens.hero,
        body: Stack(
          children: [
            Positioned.fill(
              child: AppFadeSlideIn(
                offset: Offset.zero,
                child: AppLattice(
                  color: tokens.heroLattice.withValues(alpha: 0.12),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppFadeSlideIn(
                    offset: const Offset(0, 0.3),
                    child: AppLogo(color: tokens.onHero, size: 46),
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  AppFadeSlideIn(
                    delay: AppDurations.slow,
                    offset: Offset.zero,
                    child: AppSpinner(color: tokens.accent),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Semantics(
                    label: context.l10n.appName,
                    child: const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
