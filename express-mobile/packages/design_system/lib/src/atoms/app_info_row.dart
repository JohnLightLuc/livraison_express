import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';

/// Ligne « libellé / valeur » d'une fiche d'informations.
class AppInfoRow extends StatelessWidget {
  /// Crée la ligne.
  const AppInfoRow({required this.label, required this.value, super.key});

  /// Libellé (en petites capitales).
  final String label;

  /// Valeur.
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s4,
      vertical: AppSpacing.s3,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: context.text.caption),
        const SizedBox(height: AppSpacing.s1),
        Text(value, style: context.text.label),
      ],
    ),
  );
}
