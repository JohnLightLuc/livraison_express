import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';

/// Secoue horizontalement son enfant à chaque incrément de [trigger].
class AppShake extends HookWidget {
  /// Crée une secousse ; elle se joue quand [trigger] augmente.
  const AppShake({required this.trigger, required this.child, super.key});

  /// Compteur : chaque nouvelle valeur déclenche une secousse.
  final int trigger;

  /// Contenu secoué.
  final Widget child;

  /// Amplitude maximale en pixels.
  static const double _amplitude = 9;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.shake);
    useEffect(() {
      if (trigger > 0 && !reduce) controller.forward(from: 0);
      return null;
    }, [trigger]);
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final t = controller.value;
        final dx = math.sin(t * math.pi * 6) * (1 - t) * _amplitude;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: child,
    );
  }
}
