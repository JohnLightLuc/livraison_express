import 'package:flutter/material.dart';

import '../tokens/app_curves.dart';

/// Transitions de page : fondu + glissement horizontal léger, parallaxe sortante.
abstract final class AppPageTransitions {
  /// Décalage horizontal d'entrée (fraction de la largeur).
  static const double _enterOffset = 0.08;

  /// Décalage de la page sortante (fraction de la largeur).
  static const double _exitOffset = -0.04;

  /// Construit la transition ; respecte `disableAnimations`.
  static Widget build(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final enter = CurvedAnimation(
      parent: animation,
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.exit,
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppCurves.standard,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(_exitOffset, 0),
      ).animate(exit),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.6).animate(exit),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(_enterOffset, 0),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
      ),
    );
  }
}
