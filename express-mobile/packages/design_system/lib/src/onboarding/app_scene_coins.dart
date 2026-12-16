import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';

/// Pièces dorées qui tombent doucement en boucle.
class AppSceneCoins extends HookWidget {
  /// Crée la pluie de pièces.
  const AppSceneCoins({super.key});

  // Position horizontale (fraction), décalage de phase et taille de chaque pièce.
  static const List<(double, double, double)> _coins = [
    (0.10, 0.0, 22),
    (0.28, 0.35, 16),
    (0.46, 0.7, 26),
    (0.64, 0.15, 18),
    (0.80, 0.55, 24),
    (0.92, 0.85, 14),
  ];

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.sceneLoop);
    useEffect(() {
      if (!reduce) controller.repeat();
      return null;
    }, [reduce]);
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Stack(
          children: [
            for (final (x, phase, size) in _coins)
              Positioned(
                left: box.maxWidth * x,
                top: box.maxHeight * ((controller.value + phase) % 1) - size,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.accent,
                    border: Border.all(color: tokens.accentInk, width: 2),
                  ),
                  child: SizedBox.square(dimension: size),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
