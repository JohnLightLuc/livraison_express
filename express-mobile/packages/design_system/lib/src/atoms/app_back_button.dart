import 'package:flutter/material.dart';

import 'app_icons.dart';
import 'app_round_button.dart';

/// Bouton retour rond en verre.
class AppBackButton extends StatelessWidget {
  /// Crée un bouton retour ; [semanticLabel] vient de l'i18n.
  const AppBackButton({
    required this.onPressed,
    required this.semanticLabel,
    super.key,
  });

  /// Action de retour.
  final VoidCallback onPressed;

  /// Libellé d'accessibilité.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => AppRoundButton(
    icon: AppIcons.back,
    onPressed: onPressed,
    semanticLabel: semanticLabel,
  );
}
