import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/auth/driver_document.dart';
import '../../../l10n/l10n_x.dart';
import 'pending_badge.dart';
import 'pending_steps.dart';
import 'rejected_document_card.dart';

/// Contenu de la page d'attente : étapes de la validation, ou documents à renvoyer.
class PendingContent extends StatelessWidget {
  /// Crée le contenu.
  const PendingContent({required this.rejected, super.key});

  /// Documents refusés ; vide si le dossier suit son cours.
  final List<DriverDocument> rejected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasRejected = rejected.isNotEmpty;
    return AppStaggerColumn(
      children: [
        const SizedBox(height: AppSpacing.s6),
        const PendingBadge(),
        const SizedBox(height: AppSpacing.s5),
        Text(
          hasRejected ? l10n.rejectedTitle : l10n.pendingTitle,
          style: context.text.display,
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(
          hasRejected ? l10n.rejectedBody : l10n.pendingBody,
          style: context.text.bodyMuted,
        ),
        const SizedBox(height: AppSpacing.s5),
        if (hasRejected)
          for (final document in rejected) ...[
            RejectedDocumentCard(
              key: ValueKey(document.kind),
              document: document,
            ),
            const SizedBox(height: AppSpacing.s5),
          ]
        else ...[
          const PendingSteps(),
          const SizedBox(height: AppSpacing.s3),
          Text(l10n.pendingEta, style: context.text.bodySm),
        ],
      ],
    );
  }
}
