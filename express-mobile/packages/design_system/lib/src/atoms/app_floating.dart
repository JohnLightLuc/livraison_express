import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';

/// Flottement lent et continu (décoratif).
class AppFloating extends HookWidget {
  /// Crée un flottement ; [angle] incline le contenu (radians).
  const AppFloating({
    required this.child,
    this.angle = 0,
    this.distance = 8,
    this.phase = 0,
    super.key,
  });

  /// Contenu flottant.
  final Widget child;

  /// Inclinaison de base, en radians.
  final double angle;

  /// Amplitude verticale en pixels.
  final double distance;

  /// Déphasage (0 à 1) pour désynchroniser plusieurs éléments.
  final double phase;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.float);
    useEffect(() {
      if (reduce) return null;
      controller.value = phase;
      controller.repeat(reverse: true);
      return null;
    }, [reduce]);
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final eased = AppCurves.standard.transform(controller.value);
        return Transform.translate(
          offset: Offset(0, -distance * eased),
          child: Transform.rotate(
            angle: angle + math.sin(eased * math.pi) * 0.012,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
