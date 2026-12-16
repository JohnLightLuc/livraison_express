import 'package:flutter/material.dart';

import '../context/app_context_x.dart';

/// Marque « Express » en texte (aucun logo graphique fourni).
class AppLogo extends StatelessWidget {
  /// Crée la marque ; [color] par défaut : couleur de marque du thème.
  const AppLogo({this.color, this.size = 30, super.key});

  /// Couleur du texte.
  final Color? color;

  /// Taille de police.
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    'Express',
    style: context.text.display.copyWith(
      fontSize: size,
      letterSpacing: -size * 0.04,
      color: color ?? context.tokens.brand,
    ),
  );
}
