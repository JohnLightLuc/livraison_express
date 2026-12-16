import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// Fond d'une feuille qui se tire vers le haut : coins arrondis, ombre et poignée.
class AppSheetSurface extends StatelessWidget {
  /// Crée la feuille ; [child] occupe tout l'espace sous la poignée.
  const AppSheetSurface({required this.child, super.key});

  /// Contenu de la feuille.
  final Widget child;

  static const double _grabberWidth = 44;
  static const double _grabberHeight = 5;
  static const double _shadowBlur = 24;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface100,
        borderRadius: AppRadii.sheet,
        boxShadow: [BoxShadow(color: tokens.scrim, blurRadius: _shadowBlur)],
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s2),
          DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.lineStrong,
              borderRadius: AppRadii.pill,
            ),
            child: const SizedBox(width: _grabberWidth, height: _grabberHeight),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
