import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/support/support_channel.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../support/bloc/support_state.dart';

/// Aide et support : appel, WhatsApp ou courriel vers l'équipe Express.
class HelpPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/account/help';

  /// Crée l'écran.
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SupportBloc>();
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
        leading: AppBackButton(
          semanticLabel: l10n.back,
          onPressed: () => context.pop(),
        ),
        body: SingleChildScrollView(
          child: AppStaggerColumn(
            children: [
              Text(l10n.helpTitle, style: context.text.display),
              const SizedBox(height: AppSpacing.s3),
              Text(l10n.helpIntro, style: context.text.bodyMuted),
              const SizedBox(height: AppSpacing.s2),
              BlocSelector<SupportBloc, SupportState, String?>(
                selector: (state) => state.contacts?.hours,
                builder: (context, hours) =>
                    Text(hours ?? '', style: context.text.label),
              ),
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.helpCall,
                leading: AppIcons.phone,
                onPressed: () =>
                    bloc.add(const SupportChannelOpened(SupportChannel.phone)),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.helpWhatsapp,
                leading: AppIcons.chat,
                variant: AppButtonVariant.secondary,
                onPressed: () => bloc.add(
                  const SupportChannelOpened(SupportChannel.whatsapp),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.helpEmail,
                leading: AppIcons.mail,
                variant: AppButtonVariant.secondary,
                onPressed: () =>
                    bloc.add(const SupportChannelOpened(SupportChannel.email)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
