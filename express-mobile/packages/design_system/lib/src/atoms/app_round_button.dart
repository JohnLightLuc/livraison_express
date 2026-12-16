import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_sizes.dart';
import 'app_pressable.dart';

/// Bouton rond à fond plein et contour net (retour, −, +) : lisible sur une carte
/// comme sur un panneau, au soleil comme de nuit.
class AppRoundButton extends StatelessWidget {
  /// Crée un bouton rond ; [semanticLabel] est obligatoire (accessibilité).
  const AppRoundButton({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    super.key,
  });

  /// Icône affichée.
  final IconData icon;

  /// Action ; `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// Libellé d'accessibilité.
  final String semanticLabel;

  static const double _borderWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final enabled = onPressed != null;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      child: Container(
        width: AppSizes.roundButton,
        height: AppSizes.roundButton,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.surface200,
          border: Border.all(color: tokens.lineStrong, width: _borderWidth),
        ),
        child: Icon(
          icon,
          size: AppSizes.icon,
          color: enabled ? tokens.ink : tokens.inkMuted.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
