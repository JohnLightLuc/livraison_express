import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/driver_zone_label_x.dart';
import '../../common/vehicle_kind_label_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../../session/bloc/session_state.dart';
import '../../settings/widgets/theme_preference_section.dart';

/// Compte du livreur : identité et déconnexion.
class AccountPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account';

  /// Crée l'écran.
  const AccountPage({super.key});

  static const double _avatarSize = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.tokens.surface100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: BlocSelector<SessionBloc, SessionState, Account?>(
            selector: (state) => state.account,
            builder: (context, account) {
              final fullName =
                  '${account?.firstName ?? ''} ${account?.lastName ?? ''}';
              final phoneLine = '+225 ${formatCiPhone(account?.phone ?? '')}';
              return AppStaggerColumn(
                children: [
                  const SizedBox(height: AppSpacing.s5),
                  Text(l10n.accountTitle, style: context.text.display),
                  const SizedBox(height: AppSpacing.s5),
                  Row(
                    children: [
                      AppAvatar(
                        initials: account?.initials ?? '',
                        size: _avatarSize,
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(fullName, style: context.text.heading),
                            Text(phoneLine, style: context.text.bodyMuted),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  Text(
                    l10n.accountVehicleLine(
                      account?.vehicle?.label(l10n) ?? '',
                    ),
                    style: context.text.bodyMuted,
                  ),
                  Text(
                    l10n.accountZoneLine(account?.zone?.label(l10n) ?? ''),
                    style: context.text.bodyMuted,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const ThemePreferenceSection(),
                  const SizedBox(height: AppSpacing.s6),
                  AppButton(
                    label: l10n.signOut,
                    variant: AppButtonVariant.secondary,
                    leading: AppIcons.signOut,
                    onPressed: () => context.read<SessionBloc>().add(
                      const SessionSignOutRequested(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
