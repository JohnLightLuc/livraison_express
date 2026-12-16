import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_sizes.dart';
import 'app_glass.dart';
import 'app_pressable.dart';

/// Bouton rond en verre portant une icône (retour, actions de barre).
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

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    child: SizedBox.square(
      dimension: AppSizes.roundButton,
      child: AppGlass(
        child: Icon(icon, size: AppSizes.icon, color: context.tokens.ink),
      ),
    ),
  );
}
