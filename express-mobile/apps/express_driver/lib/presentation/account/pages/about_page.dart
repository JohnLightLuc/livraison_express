import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/app_info_bloc.dart';
import '../bloc/app_info_state.dart';

/// À propos : logo, accroche, version installée.
///
/// Le `BlocProvider<AppInfoBloc>` est fourni par le routeur.
class AboutPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/about';

  /// Crée l'écran.
  const AboutPage({super.key});

  static const double _logoSize = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScreen(
      leading: AppBackButton(
        semanticLabel: l10n.back,
        onPressed: () => context.pop(),
      ),
      body: Center(
        child: BlocBuilder<AppInfoBloc, AppInfoState>(
          builder: (context, state) {
            final version = state.version;
            return AppStaggerColumn(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const AppLogo(size: _logoSize),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  l10n.aboutTagline,
                  style: context.text.bodyMuted,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s5),
                if (version != null)
                  Text(
                    l10n.aboutVersion(version.name, version.build),
                    style: context.text.label,
                  ),
                const SizedBox(height: AppSpacing.s2),
                Text(l10n.aboutCopyright, style: context.text.bodySm),
              ],
            );
          },
        ),
      ),
    );
  }
}
