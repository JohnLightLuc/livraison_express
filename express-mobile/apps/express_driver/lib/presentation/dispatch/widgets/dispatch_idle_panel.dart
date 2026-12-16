import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Panneau d'attente en verre : illustration, titre et indication.
class DispatchIdlePanel extends StatelessWidget {
  /// Crée le panneau.
  const DispatchIdlePanel({
    required this.illustration,
    required this.title,
    required this.hint,
    super.key,
  });

  /// Scène affichée.
  final AppIllustrationKind illustration;

  /// Titre.
  final String title;

  /// Indication.
  final String hint;

  static const double _illustrationWidth = 110;

  @override
  Widget build(BuildContext context) => AppGlass(
    overMap: true,
    borderRadius: AppRadii.sheet,
    padding: const EdgeInsets.all(AppSpacing.s5),
    child: Row(
      children: [
        AppFloating(
          distance: 4,
          child: AppIllustration(
            kind: illustration,
            label: title,
            width: _illustrationWidth,
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.heading),
              const SizedBox(height: AppSpacing.s1),
              Text(hint, style: context.text.bodyMuted),
            ],
          ),
        ),
      ],
    ),
  );
}
