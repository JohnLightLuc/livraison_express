import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../settings/widgets/theme_preference_section.dart';

/// Choix de l'apparence : clair (par défaut), sombre ou automatique.
class AppearancePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/appearance';

  /// Crée l'écran.
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScreen(
      leading: AppBackButton(
        semanticLabel: l10n.back,
        onPressed: () => context.pop(),
      ),
      body: SingleChildScrollView(
        child: AppStaggerColumn(
          children: [
            Text(l10n.appearanceTitle, style: context.text.display),
            const SizedBox(height: AppSpacing.s3),
            Text(l10n.appearanceHint, style: context.text.bodyMuted),
            const SizedBox(height: AppSpacing.s5),
            const ThemePreferenceSection(),
          ],
        ),
      ),
    );
  }
}
