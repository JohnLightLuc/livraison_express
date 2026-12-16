import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';

/// Curseur clignotant pour les affichages de saisie personnalisés.
class AppBlinkingCaret extends HookWidget {
  /// Crée un curseur de [height] px, de couleur [color].
  const AppBlinkingCaret({required this.color, this.height = 26, super.key});

  /// Couleur du curseur.
  final Color color;

  /// Hauteur du curseur.
  final double height;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.loop);
    useEffect(() {
      if (!reduce) controller.repeat(reverse: true);
      return null;
    }, [reduce]);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.15, end: 1).animate(controller),
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, borderRadius: AppRadii.pill),
        child: SizedBox(width: 2.5, height: height),
      ),
    );
  }
}
