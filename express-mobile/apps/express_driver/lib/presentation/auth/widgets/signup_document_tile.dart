import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Ligne d'un document : miniature de la photo prise, ou icône d'appareil photo.
class SignupDocumentTile extends StatelessWidget {
  /// Crée la ligne ; [photoPath] est le fichier local de la photo, s'il existe.
  const SignupDocumentTile({
    required this.label,
    required this.photoPath,
    required this.onPressed,
    super.key,
  });

  /// Nom du document.
  final String label;

  /// Chemin de la photo ajoutée, ou `null`.
  final String? photoPath;

  /// Appelé au tap.
  final VoidCallback onPressed;

  static const double _thumb = 48;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final added = photoPath != null;
    return Semantics(
      checked: added,
      child: AppPressable(
        onPressed: onPressed,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: added ? tokens.brandTint : tokens.surface200,
            borderRadius: AppRadii.lg,
            border: Border.all(
              color: added ? tokens.brand : tokens.line,
              width: added ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadii.md,
                child: SizedBox.square(
                  dimension: _thumb,
                  child: added
                      ? Image.file(
                          File(photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: tokens.surface300,
                            child: Icon(AppIcons.check, color: tokens.brand),
                          ),
                        )
                      : ColoredBox(
                          color: tokens.surface300,
                          child: Icon(AppIcons.camera, color: tokens.inkMuted),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(child: Text(label, style: context.text.label)),
              Text(
                added ? l10n.signupDocEdit : l10n.signupDocAdd,
                style: context.text.bodySm.copyWith(
                  color: added ? tokens.brand : tokens.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
