import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';

/// Conditions d'utilisation.
class TermsPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/terms';

  /// Crée l'écran.
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScreen(
      leading: AppBackButton(
        semanticLabel: l10n.back,
        onPressed: () => context.pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.termsTitle, style: context.text.display),
          const SizedBox(height: AppSpacing.s4),
          Expanded(
            child: AppLegalDocument(
              updated: l10n.termsUpdated,
              intro: l10n.termsIntro,
              sections: [
                AppLegalSection(
                  title: l10n.termsS1Title,
                  body: l10n.termsS1Body,
                ),
                AppLegalSection(
                  title: l10n.termsS2Title,
                  body: l10n.termsS2Body,
                ),
                AppLegalSection(
                  title: l10n.termsS3Title,
                  body: l10n.termsS3Body,
                ),
                AppLegalSection(
                  title: l10n.termsS4Title,
                  body: l10n.termsS4Body,
                ),
                AppLegalSection(
                  title: l10n.termsS5Title,
                  body: l10n.termsS5Body,
                ),
                AppLegalSection(
                  title: l10n.termsS6Title,
                  body: l10n.termsS6Body,
                ),
                AppLegalSection(
                  title: l10n.termsS7Title,
                  body: l10n.termsS7Body,
                ),
                AppLegalSection(
                  title: l10n.termsS8Title,
                  body: l10n.termsS8Body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
