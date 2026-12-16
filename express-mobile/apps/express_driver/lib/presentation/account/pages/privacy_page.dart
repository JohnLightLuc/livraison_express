import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';

/// Politique de confidentialité.
class PrivacyPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/privacy';

  /// Crée l'écran.
  const PrivacyPage({super.key});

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
          Text(l10n.privacyTitle, style: context.text.display),
          const SizedBox(height: AppSpacing.s4),
          Expanded(
            child: AppLegalDocument(
              updated: l10n.privacyUpdated,
              intro: l10n.privacyIntro,
              sections: [
                AppLegalSection(
                  title: l10n.privacyS1Title,
                  body: l10n.privacyS1Body,
                ),
                AppLegalSection(
                  title: l10n.privacyS2Title,
                  body: l10n.privacyS2Body,
                ),
                AppLegalSection(
                  title: l10n.privacyS3Title,
                  body: l10n.privacyS3Body,
                ),
                AppLegalSection(
                  title: l10n.privacyS4Title,
                  body: l10n.privacyS4Body,
                ),
                AppLegalSection(
                  title: l10n.privacyS5Title,
                  body: l10n.privacyS5Body,
                ),
                AppLegalSection(
                  title: l10n.privacyS6Title,
                  body: l10n.privacyS6Body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
