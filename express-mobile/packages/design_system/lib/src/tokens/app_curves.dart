import 'package:flutter/animation.dart';

/// Courbes d'animation.
abstract final class AppCurves {
  /// Entrée marquée, arrivée très douce.
  static const Curve emphasized = Cubic(0.2, 0.8, 0.2, 1);

  /// Mouvement standard.
  static const Curve standard = Curves.easeInOutCubic;

  /// Sortie rapide.
  static const Curve exit = Curves.easeInCubic;

  /// Léger rebond à l'arrivée.
  static const Curve overshoot = Curves.easeOutBack;
}
