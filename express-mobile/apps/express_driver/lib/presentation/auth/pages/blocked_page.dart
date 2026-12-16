import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/support/support_channel.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../../session/bloc/session_state.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../support/bloc/support_state.dart';
import '../widgets/blocked_badge.dart';
import '../widgets/blocked_info_card.dart';

/// Compte bloqué : motif, moyens de contacter Express, déconnexion.
class BlockedPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/blocked';

  /// Crée l'écran.
  const BlockedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SupportBloc, SupportState>(
      listenWhen: (p, n) => p.failureTick != n.failureTick,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        AppHaptics.error();
        showAppToast(
          context,
          failure.localized(l10n),
          tone: AppToastTone.error,
        );
      },
      child: AppScreen(
        body: SingleChildScrollView(
          child: BlocSelector<SessionBloc, SessionState, String?>(
            selector: (state) => state.account?.blockReason,
            builder: (context, reason) => AppStaggerColumn(
              children: [
                const SizedBox(height: AppSpacing.s6),
                const BlockedBadge(),
                const SizedBox(height: AppSpacing.s5),
                Text(l10n.blockedTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.blockedBody, style: context.text.bodyMuted),
                if (reason != null) ...[
                  const SizedBox(height: AppSpacing.s5),
                  BlockedInfoCard(
                    label: l10n.blockedReasonLabel,
                    value: reason,
                  ),
                ],
                const SizedBox(height: AppSpacing.s3),
                BlockedInfoCard(
                  label: l10n.blockedContactTitle,
                  value: l10n.blockedContactPhone,
                  detail: l10n.blockedContactDetails,
                ),
              ],
            ),
          ),
        ),
        footer: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.blockedCall,
                    variant: AppButtonVariant.secondary,
                    leading: AppIcons.phone,
                    onPressed: () => context.read<SupportBloc>().add(
                      const SupportChannelOpened(SupportChannel.phone),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: AppButton(
                    label: l10n.blockedWhatsapp,
                    leading: AppIcons.chat,
                    onPressed: () => context.read<SupportBloc>().add(
                      const SupportChannelOpened(SupportChannel.whatsapp),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.signOut,
              variant: AppButtonVariant.ghost,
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
