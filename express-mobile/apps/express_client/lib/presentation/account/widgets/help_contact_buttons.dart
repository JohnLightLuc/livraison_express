import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/support/support_channel.dart';
import '../../../l10n/l10n_x.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../support/bloc/support_state.dart';

/// Appel, WhatsApp et courriel vers Express ; un moyen non renseigné n'est pas proposé.
class HelpContactButtons extends StatelessWidget {
  /// Crée les boutons.
  const HelpContactButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SupportBloc, SupportState>(
      buildWhen: (p, n) => p.contacts != n.contacts,
      builder: (context, state) {
        final bloc = context.read<SupportBloc>();
        final buttons = [
          if (state.offers(SupportChannel.phone))
            AppButton(
              label: l10n.helpCall,
              leading: AppIcons.phone,
              onPressed: () =>
                  bloc.add(const SupportChannelOpened(SupportChannel.phone)),
            ),
          if (state.offers(SupportChannel.whatsapp))
            AppButton(
              label: l10n.helpWhatsapp,
              leading: AppIcons.chat,
              variant: AppButtonVariant.secondary,
              onPressed: () =>
                  bloc.add(const SupportChannelOpened(SupportChannel.whatsapp)),
            ),
          if (state.offers(SupportChannel.email))
            AppButton(
              label: l10n.helpEmail,
              leading: AppIcons.mail,
              variant: AppButtonVariant.secondary,
              onPressed: () =>
                  bloc.add(const SupportChannelOpened(SupportChannel.email)),
            ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, button) in buttons.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s2),
              button,
            ],
          ],
        );
      },
    );
  }
}
