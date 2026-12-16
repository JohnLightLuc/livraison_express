import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Carte d'information : légende en capitales, valeur, détail optionnel.
class BlockedInfoCard extends StatelessWidget {
  /// Crée la carte.
  const BlockedInfoCard({
    required this.label,
    required this.value,
    this.detail,
    super.key,
  });

  /// Légende.
  final String label;

  /// Texte principal.
  final String value;

  /// Complément en texte secondaire.
  final String? detail;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      color: context.tokens.surface200,
      borderRadius: AppRadii.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: context.text.caption),
        const SizedBox(height: AppSpacing.s1),
        Text(
          value,
          style: context.text.label.copyWith(fontSize: AppFontSizes.body),
        ),
        if (detail != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(detail!, style: context.text.bodySm),
        ],
      ],
    ),
  );
}
