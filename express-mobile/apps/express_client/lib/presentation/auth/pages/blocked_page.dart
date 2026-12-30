import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../../session/bloc/session_state.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../support/bloc/support_state.dart';
import '../widgets/blocked_badge.dart';
import '../widgets/blocked_contact_buttons.dart';
import '../widgets/blocked_contact_card.dart';
import '../widgets/blocked_info_card.dart';

/// Compte bloqué : motif, moyens de contacter Express, déconnexion.
class BlockedPage extends HookWidget {
  /// Chemin de la route.
  static const path = '/blocked';

  /// Crée l'écran.
  const BlockedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final support = context.read<SupportBloc>();
    useEffect(() {
      if (support.state.contacts == null) support.add(const SupportStarted());
      return null;
    }, const []);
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
                const BlockedContactCard(),
              ],
            ),
          ),
        ),
        footer: Column(
          children: [
            const BlockedContactButtons(),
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
