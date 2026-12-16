import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import 'flow_lines_painter.dart';

/// Courbes fluides en arrière-plan d'une scène d'introduction.
class AppFlowLines extends HookWidget {
  /// Crée les courbes.
  const AppFlowLines({super.key});

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(
      duration: AppDurations.sceneLoop * 2,
    );
    useEffect(() {
      if (!reduce) controller.repeat();
      return null;
    }, [reduce]);
    final color = context.tokens.brand;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: FlowLinesPainter(phase: controller.value, color: color),
      ),
    );
  }
}
