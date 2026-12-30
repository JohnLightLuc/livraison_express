import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/support/support_channel.dart';
import '../../../l10n/l10n_x.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_event.dart';
import '../../support/bloc/support_state.dart';

/// Appel et WhatsApp vers Express ; un moyen non renseigné n'est pas proposé.
class BlockedContactButtons extends StatelessWidget {
  /// Crée les boutons.
  const BlockedContactButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SupportBloc, SupportState>(
      buildWhen: (p, n) => p.contacts != n.contacts,
      builder: (context, state) {
        final buttons = [
          if (state.offers(SupportChannel.phone))
            AppButton(
              label: l10n.blockedCall,
              variant: AppButtonVariant.secondary,
              leading: AppIcons.phone,
              onPressed: () => context.read<SupportBloc>().add(
                const SupportChannelOpened(SupportChannel.phone),
              ),
            ),
          if (state.offers(SupportChannel.whatsapp))
            AppButton(
              label: l10n.blockedWhatsapp,
              leading: AppIcons.chat,
              onPressed: () => context.read<SupportBloc>().add(
                const SupportChannelOpened(SupportChannel.whatsapp),
              ),
            ),
        ];
        if (buttons.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s2),
          child: Row(
            children: [
              for (final (i, button) in buttons.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s3),
                Expanded(child: button),
              ],
            ],
          ),
        );
      },
    );
  }
}
