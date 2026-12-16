import 'package:flutter/material.dart';

import '../atoms/app_floating.dart';
import '../atoms/app_illustration.dart';
import '../atoms/app_illustration_kind.dart';
import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';

/// État vide : illustration qui flotte, titre et indication, centrés.
class AppEmptyState extends StatelessWidget {
  /// Crée l'état vide.
  const AppEmptyState({
    required this.illustration,
    required this.title,
    required this.hint,
    super.key,
  });

  /// Scène affichée.
  final AppIllustrationKind illustration;

  /// Titre.
  final String title;

  /// Indication sous le titre.
  final String hint;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFloating(
          distance: 5,
          child: AppIllustration(kind: illustration, label: title),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(title, style: context.text.heading),
        const SizedBox(height: AppSpacing.s2),
        Text(hint, style: context.text.bodyMuted, textAlign: TextAlign.center),
      ],
    ),
  );
}
