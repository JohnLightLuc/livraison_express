import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/driver_zone_label_x.dart';
import '../../common/vehicle_kind_label_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_state.dart';

/// Informations personnelles du compte (lecture seule pour l'instant).
class ProfilePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/profile';

  /// Crée l'écran.
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScreen(
      leading: AppBackButton(
        semanticLabel: l10n.back,
        onPressed: () => context.pop(),
      ),
      body: SingleChildScrollView(
        child: BlocSelector<SessionBloc, SessionState, Account?>(
          selector: (state) => state.account,
          builder: (context, account) {
            final status = switch (account?.status) {
              AccountStatus.active => l10n.statusActive,
              AccountStatus.pending => l10n.statusPending,
              AccountStatus.blocked => l10n.statusBlocked,
              null => '',
            };
            return AppStaggerColumn(
              children: [
                Text(l10n.profileTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s5),
                AppMenuGroup(
                  children: [
                    AppInfoRow(
                      label: l10n.profileLastName,
                      value: account?.lastName ?? '',
                    ),
                    AppInfoRow(
                      label: l10n.profileFirstName,
                      value: account?.firstName ?? '',
                    ),
                    AppInfoRow(
                      label: l10n.profilePhone,
                      value: '+225 ${formatCiPhone(account?.phone ?? '')}',
                    ),
                    AppInfoRow(
                      label: l10n.profileZone,
                      value: account?.zone?.label(l10n) ?? '',
                    ),
                    AppInfoRow(
                      label: l10n.profileVehicle,
                      value: account?.vehicle?.label(l10n) ?? '',
                    ),
                    AppInfoRow(label: l10n.profileStatus, value: status),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(l10n.profileEditHint, style: context.text.bodySm),
              ],
            );
          },
        ),
      ),
    );
  }
}
