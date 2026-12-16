import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import 'line_art_painter.dart';
import 'line_stroke.dart';

/// Illustration au trait : les traits se dessinent selon [progress] (lié au
/// défilement) et les éléments vivants (pointillés, rayons, roues) bougent en boucle.
class AppLineDrawing extends HookWidget {
  /// Crée l'illustration.
  const AppLineDrawing({
    required this.strokes,
    required this.progress,
    super.key,
  });

  /// Traits à dessiner.
  final List<LineStroke> strokes;

  /// Avancement du tracé de 0 à 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.sceneLoop);
    useEffect(() {
      if (!reduce) controller.repeat();
      return null;
    }, [reduce]);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: LineArtPainter(
          strokes: strokes,
          progress: progress,
          phase: controller.value,
        ),
      ),
    );
  }
}
