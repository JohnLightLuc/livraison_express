import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/auth/photo_source.dart';
import '../../../l10n/l10n_x.dart';

/// Panneau bas : prendre une photo, choisir dans la galerie ou retirer la photo.
class DocumentSourceSheet extends StatelessWidget {
  /// Crée le panneau pour le document [title] ; [onRemove] est absent s'il n'y a rien à retirer.
  const DocumentSourceSheet({
    required this.title,
    required this.onSource,
    this.onRemove,
    super.key,
  });

  /// Nom du document.
  final String title;

  /// Appelé avec l'origine choisie.
  final ValueChanged<PhotoSource> onSource;

  /// Appelé pour retirer la photo existante.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.heading),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: l10n.documentSheetCamera,
              leading: AppIcons.camera,
              onPressed: () => onSource(PhotoSource.camera),
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.documentSheetGallery,
              leading: AppIcons.gallery,
              variant: AppButtonVariant.secondary,
              onPressed: () => onSource(PhotoSource.gallery),
            ),
            if (onRemove != null) ...[
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.documentSheetRemove,
                leading: AppIcons.trash,
                variant: AppButtonVariant.ghost,
                onPressed: onRemove,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
