import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../bloc/pending_bloc.dart';
import '../bloc/pending_event.dart';
import '../bloc/pending_state.dart';
import '../bloc/pending_status.dart';
import '../widgets/pending_badge.dart';
import '../widgets/pending_steps.dart';

/// Dossier en validation : reste affichée tant qu'Express n'a pas validé le compte.
///
/// Le `BlocProvider<PendingBloc>` est fourni par le routeur. Quand le compte
/// devient actif, la session change et le routeur ouvre l'application.
class PendingPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/pending';

  /// Crée l'écran.
  const PendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PendingBloc, PendingState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == PendingStatus.failure && state.failure != null) {
          AppHaptics.error();
          showAppToast(
            context,
            state.failure!.localized(l10n),
            tone: AppToastTone.error,
          );
        }
      },
      builder: (context, state) => AppScreen(
        body: RefreshIndicator(
          color: context.tokens.brand,
          onRefresh: () {
            final bloc = context.read<PendingBloc>()
              ..add(const PendingRefreshRequested());
            return bloc.stream.firstWhere(
              (s) => s.status != PendingStatus.checking,
            );
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: AppStaggerColumn(
              children: [
                const SizedBox(height: AppSpacing.s6),
                const PendingBadge(),
                const SizedBox(height: AppSpacing.s5),
                Text(l10n.pendingTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.pendingBody, style: context.text.bodyMuted),
                const SizedBox(height: AppSpacing.s5),
                const PendingSteps(),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.pendingEta, style: context.text.bodySm),
              ],
            ),
          ),
        ),
        footer: Column(
          children: [
            AppButton(
              label: l10n.pendingRefresh,
              variant: AppButtonVariant.secondary,
              isLoading: state.status == PendingStatus.checking,
              onPressed: () => context.read<PendingBloc>().add(
                const PendingRefreshRequested(),
              ),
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
