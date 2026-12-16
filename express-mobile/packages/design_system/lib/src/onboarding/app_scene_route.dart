import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import 'route_painter.dart';

/// Trajet qui se trace en boucle sur une carte stylisée.
class AppSceneRoute extends HookWidget {
  /// Crée le trajet.
  const AppSceneRoute({super.key});

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(
      duration: AppDurations.routeDraw * 2,
    );
    useEffect(() {
      if (reduce) {
        controller.value = 1;
      } else {
        controller.repeat(reverse: false);
      }
      return null;
    }, [reduce]);
    final tokens = context.tokens;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Trace pendant la première moitié, puis marque une pause.
        final t = AppCurves.emphasized.transform(
          (controller.value * 1.6).clamp(0.0, 1.0),
        );
        return CustomPaint(
          size: Size.infinite,
          painter: RoutePainter(
            progress: t,
            base: tokens.brand.withValues(alpha: 0.18),
            line: tokens.brand,
            head: tokens.accent,
          ),
        );
      },
    );
  }
}
