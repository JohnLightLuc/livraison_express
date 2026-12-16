import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Ligne « libellé … montant » du décompte d'une course.
class SettlementRow extends StatelessWidget {
  /// Crée la ligne ; [emphasis] met le montant en avant.
  const SettlementRow({
    required this.label,
    required this.value,
    this.emphasis = false,
    super.key,
  });

  /// Libellé.
  final String label;

  /// Montant formaté.
  final String value;

  /// Vrai pour le total.
  final bool emphasis;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: emphasis ? context.text.label : context.text.bodyMuted,
          ),
        ),
        Text(
          value,
          style: emphasis
              ? context.text.heading.copyWith(color: context.tokens.brand)
              : context.text.label,
        ),
      ],
    ),
  );
}
