import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/driver_document.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/document_kind_label_x.dart';
import '../bloc/replace_document_bloc.dart';
import '../bloc/replace_document_event.dart';
import '../bloc/replace_document_state.dart';
import 'document_source_sheet.dart';
import 'signup_document_tile.dart';
import 'signup_expiry_row.dart';

/// Document refusé : motif, nouvelle photo, date d'expiration et envoi.
class RejectedDocumentCard extends StatelessWidget {
  /// Crée la carte.
  const RejectedDocumentCard({required this.document, super.key});

  /// Document refusé.
  final DriverDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final kind = document.kind;
    final reason = document.rejectionReason;
    return BlocBuilder<ReplaceDocumentBloc, ReplaceDocumentState>(
      builder: (context, state) {
        final bloc = context.read<ReplaceDocumentBloc>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SignupDocumentTile(
              label: kind.label(l10n),
              photoPath: state.photos[kind],
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (sheetContext) => DocumentSourceSheet(
                  title: kind.label(l10n),
                  onSource: (source) {
                    Navigator.of(sheetContext).pop();
                    bloc.add(
                      ReplaceDocumentPhotoRequested(kind: kind, source: source),
                    );
                  },
                ),
              ),
            ),
            if (reason != null) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.rejectedReason(reason),
                style: context.text.bodySm.copyWith(color: tokens.danger),
              ),
            ],
            if (kind.requiresExpiry && state.photos.containsKey(kind))
              SignupExpiryRow(
                date: state.expiries[kind],
                onPicked: (date) =>
                    bloc.add(ReplaceDocumentExpirySet(kind: kind, date: date)),
              ),
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.rejectedSend,
              isLoading: state.sending == kind,
              onPressed: state.canSend(kind)
                  ? () => bloc.add(ReplaceDocumentSubmitted(kind))
                  : null,
            ),
          ],
        );
      },
    );
  }
}
