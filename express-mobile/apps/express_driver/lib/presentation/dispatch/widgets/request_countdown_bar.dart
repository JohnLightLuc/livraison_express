import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// Barre qui se vide pendant le délai de réponse ; appelle [onExpired] à la fin.
class RequestCountdownBar extends HookWidget {
  /// Crée la barre pour [seconds] secondes.
  const RequestCountdownBar({
    required this.seconds,
    required this.onExpired,
    super.key,
  });

  /// Durée du délai.
  final int seconds;

  /// Appelé quand le délai est écoulé.
  final VoidCallback onExpired;

  static const double _height = 5;

  @override
  Widget build(BuildContext context) {
    // Un délai réel, pas une animation décorative : il ne doit pas être
    // raccourci quand le système réduit les animations (accessibilité).
    final controller = useAnimationController(
      duration: Duration(seconds: seconds),
      animationBehavior: AnimationBehavior.preserve,
    );
    useEffect(() {
      controller
        ..forward(from: 0)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) onExpired();
        });
      return null;
    }, const []);
    final tokens = context.tokens;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ClipRRect(
        borderRadius: AppRadii.pill,
        child: SizedBox(
          height: _height,
          child: LinearProgressIndicator(
            value: 1 - controller.value,
            backgroundColor: tokens.surface300,
            color: tokens.accent,
          ),
        ),
      ),
    );
  }
}
