import 'package:flutter/material.dart';

import '../context/app_context_x.dart';

/// Soleil doré avec halo, pour le ciel d'une scène.
class AppSceneSun extends StatelessWidget {
  /// Crée le soleil ; [size] est son diamètre.
  const AppSceneSun({this.size = 110, super.key});

  /// Diamètre du disque.
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tokens.accent,
        boxShadow: [
          BoxShadow(
            color: tokens.accent.withValues(alpha: 0.35),
            blurRadius: size * 0.8,
            spreadRadius: size * 0.25,
          ),
        ],
      ),
      child: SizedBox.square(dimension: size),
    );
  }
}
