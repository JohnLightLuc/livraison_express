import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../l10n/l10n_x.dart';
import '../../account/pages/about_page.dart';
import '../../account/pages/appearance_page.dart';
import '../../account/pages/help_page.dart';
import '../../account/pages/privacy_page.dart';
import '../../account/pages/profile_page.dart';
import '../../account/pages/terms_page.dart';
import '../../account/widgets/account_header.dart';
import '../../common/theme_preference_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../../session/bloc/session_state.dart';
import '../../settings/bloc/theme_bloc.dart';
import '../../settings/bloc/theme_state.dart';

/// Compte : identité, menus (informations, apparence, aide, textes légaux) et déconnexion.
class AccountPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account';

  /// Crée l'écran.
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.tokens.surface100,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.s5,
            AppSpacing.gutter,
            AppSpacing.s8 * 3,
          ),
          children: [
            Text(l10n.accountTitle, style: context.text.display),
            const SizedBox(height: AppSpacing.s5),
            BlocSelector<SessionBloc, SessionState, Account?>(
              selector: (state) => state.account,
              builder: (context, account) => AccountHeader(account: account),
            ),
            const SizedBox(height: AppSpacing.s5),
            AppMenuGroup(
              children: [
                AppMenuTile(
                  icon: AppIcons.profile,
                  label: l10n.accountMenuProfile,
                  onPressed: () => context.push(ProfilePage.path),
                ),
                BlocBuilder<ThemeBloc, ThemeState>(
                  builder: (context, theme) => AppMenuTile(
                    icon: AppIcons.appearance,
                    label: l10n.accountMenuAppearance,
                    value: theme.preference.label(l10n),
                    onPressed: () => context.push(AppearancePage.path),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppMenuGroup(
              children: [
                AppMenuTile(
                  icon: AppIcons.help,
                  label: l10n.accountMenuHelp,
                  onPressed: () => context.push(HelpPage.path),
                ),
                AppMenuTile(
                  icon: AppIcons.terms,
                  label: l10n.accountMenuTerms,
                  onPressed: () => context.push(TermsPage.path),
                ),
                AppMenuTile(
                  icon: AppIcons.privacy,
                  label: l10n.accountMenuPrivacy,
                  onPressed: () => context.push(PrivacyPage.path),
                ),
                AppMenuTile(
                  icon: AppIcons.about,
                  label: l10n.accountMenuAbout,
                  onPressed: () => context.push(AboutPage.path),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.signOut,
              variant: AppButtonVariant.secondary,
              leading: AppIcons.signOut,
              onPressed: () => context.read<SessionBloc>().add(
                const SessionSignOutRequested(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
