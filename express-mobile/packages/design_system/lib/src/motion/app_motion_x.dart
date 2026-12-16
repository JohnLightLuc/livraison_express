import 'package:flutter/widgets.dart';

/// Accès aux préférences de mouvement de l'utilisateur.
extension AppMotionX on BuildContext {
  /// Vrai si l'utilisateur a demandé de réduire les animations.
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;

  /// [duration] ou [Duration.zero] si les animations sont réduites.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
