import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/application_form_error.dart';
import '../../../domain/entities/auth/document_kind.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/document_kind_label_x.dart';
import '../bloc/signup_bloc.dart';
import '../bloc/signup_event.dart';
import '../bloc/signup_state.dart';
import 'document_source_sheet.dart';
import 'signup_document_tile.dart';

/// Étape 2 : documents à fournir pour activer le compte.
class SignupDocumentsStep extends StatelessWidget {
  /// Crée l'étape.
  const SignupDocumentsStep({required this.state, super.key});

  /// État courant du formulaire.
  final SignupState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SignupBloc>();
    final missing = state.errors.contains(
      ApplicationFormError.documentsMissing,
    );
    return AppStaggerColumn(
      children: [
        Text(l10n.signupDocsTitle, style: context.text.display),
        const SizedBox(height: AppSpacing.s3),
        Text(l10n.signupDocsSubtitle, style: context.text.bodyMuted),
        const SizedBox(height: AppSpacing.s5),
        for (final kind in DocumentKind.values) ...[
          SignupDocumentTile(
            label: kind.label(l10n),
            photoPath: state.documents[kind],
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (sheetContext) => DocumentSourceSheet(
                title: kind.label(l10n),
                onSource: (source) {
                  Navigator.of(sheetContext).pop();
                  bloc.add(SignupDocumentRequested(kind: kind, source: source));
                },
                onRemove: state.documents.containsKey(kind)
                    ? () {
                        Navigator.of(sheetContext).pop();
                        bloc.add(SignupDocumentRemoved(kind));
                      }
                    : null,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
        if (missing) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.errorDocumentsMissing,
            style: context.text.bodySm.copyWith(color: context.tokens.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        Text(l10n.signupTerms, style: context.text.bodySm),
      ],
    );
  }
}
