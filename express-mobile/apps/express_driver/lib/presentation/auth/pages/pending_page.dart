import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_event.dart';
import '../../session/bloc/session_state.dart';
import '../bloc/pending_bloc.dart';
import '../bloc/pending_event.dart';
import '../bloc/pending_state.dart';
import '../bloc/pending_status.dart';
import '../bloc/replace_document_bloc.dart';
import '../bloc/replace_document_state.dart';
import '../bloc/replace_document_status.dart';
import '../widgets/pending_content.dart';

/// Dossier en validation : reste affichée tant qu'Express n'a pas validé le compte.
///
/// Un document refusé s'y corrige et s'y renvoie. Les `BlocProvider` de
/// [PendingBloc] et [ReplaceDocumentBloc] sont fournis par le routeur. Quand le
/// compte devient actif, la session change et le routeur ouvre l'application.
class PendingPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/pending';

  /// Crée l'écran.
  const PendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<ReplaceDocumentBloc, ReplaceDocumentState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == ReplaceDocumentStatus.sent) {
          showAppToast(
            context,
            l10n.rejectedSentToast,
            tone: AppToastTone.success,
          );
        } else if (state.failure case final failure?) {
          AppHaptics.error();
          showAppToast(
            context,
            failure.localized(l10n),
            tone: AppToastTone.error,
          );
        }
      },
      child: BlocConsumer<PendingBloc, PendingState>(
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
              child: BlocSelector<SessionBloc, SessionState, Account?>(
                selector: (state) => state.account,
                builder: (context, account) => PendingContent(
                  // Repart de zéro quand on passe de l'attente à la correction.
                  key: ValueKey(account?.rejectedDocuments.length),
                  rejected: account?.rejectedDocuments ?? const [],
                ),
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
      ),
    );
  }
}
