import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import 'radar_painter.dart';

/// Anneaux de radar animés en boucle, autour d'un [child] central.
class AppSceneRadar extends HookWidget {
  /// Crée le radar.
  const AppSceneRadar({required this.size, this.child, super.key});

  /// Côté de la zone du radar.
  final double size;

  /// Élément au centre (véhicule, repère).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.sceneLoop);
    useEffect(() {
      if (!reduce) controller.repeat();
      return null;
    }, [reduce]);
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => CustomPaint(
          painter: RadarPainter(
            progress: controller.value,
            color: context.tokens.brand,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
