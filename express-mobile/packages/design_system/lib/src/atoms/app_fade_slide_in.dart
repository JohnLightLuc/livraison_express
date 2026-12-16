import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';

/// Entrée en fondu + glissement vertical, avec un [delay] optionnel.
class AppFadeSlideIn extends HookWidget {
  /// Crée une entrée animée ; elle se joue une fois, à l'insertion.
  const AppFadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.12),
    super.key,
  });

  /// Contenu.
  final Widget child;

  /// Attente avant le départ.
  final Duration delay;

  /// Décalage de départ (fraction de la taille du contenu).
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.slow);
    useEffect(() {
      if (reduce) {
        controller.value = 1;
        return null;
      }
      final timer = Timer(delay, controller.forward);
      return timer.cancel;
    }, [reduce]);
    final curved = CurvedAnimation(
      parent: controller,
      curve: AppCurves.emphasized,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
