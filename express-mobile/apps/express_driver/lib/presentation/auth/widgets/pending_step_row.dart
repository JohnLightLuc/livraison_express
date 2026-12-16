import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Une étape de la validation : faite, en cours ou à venir.
class PendingStepRow extends StatelessWidget {
  /// Crée la ligne.
  const PendingStepRow({
    required this.label,
    required this.done,
    required this.current,
    super.key,
  });

  /// Intitulé de l'étape.
  final String label;

  /// Vrai si l'étape est terminée.
  final bool done;

  /// Vrai si l'étape est en cours.
  final bool current;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = done
        ? tokens.brand
        : current
        ? tokens.accentInk
        : tokens.inkMuted;
    return Row(
      children: [
        Icon(
          done
              ? AppIcons.checkCircle
              : current
              ? AppIcons.hourglass
              : AppIcons.circle,
          color: color,
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Text(
            label,
            style: context.text.label.copyWith(
              color: done || current ? tokens.ink : tokens.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}
