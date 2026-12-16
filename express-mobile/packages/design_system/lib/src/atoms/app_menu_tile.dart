import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';
import 'app_icons.dart';
import 'app_pressable.dart';

/// Ligne de menu : icône, libellé, valeur facultative et flèche.
class AppMenuTile extends StatelessWidget {
  /// Crée la ligne ; [value] s'affiche à droite (ex. version, apparence).
  const AppMenuTile({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.value,
    super.key,
  });

  /// Icône de la ligne.
  final IconData icon;

  /// Libellé.
  final String label;

  /// Valeur affichée avant la flèche.
  final String? value;

  /// Appelé au tap.
  final VoidCallback onPressed;

  static const double _iconBox = 40;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      pressedScale: 0.985,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.brandTint,
                borderRadius: BorderRadius.circular(_iconBox / 3),
              ),
              child: SizedBox.square(
                dimension: _iconBox,
                child: Icon(icon, size: 20, color: tokens.brand),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: Text(label, style: context.text.label)),
            if (value != null) ...[
              Text(value!, style: context.text.bodySm),
              const SizedBox(width: AppSpacing.s2),
            ],
            Icon(AppIcons.next, size: 18, color: tokens.inkMuted),
          ],
        ),
      ),
    );
  }
}
