import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../haptics/app_haptics.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';

/// Zone interactive avec retour d'échelle à la pression et retour haptique.
class AppPressable extends HookWidget {
  /// Crée une zone pressable ; sans [onPressed], elle est inactive.
  const AppPressable({
    required this.child,
    this.onPressed,
    this.semanticLabel,
    this.pressedScale = 0.96,
    this.haptic = true,
    super.key,
  });

  /// Contenu.
  final Widget child;

  /// Action ; `null` désactive la zone.
  final VoidCallback? onPressed;

  /// Libellé d'accessibilité.
  final String? semanticLabel;

  /// Échelle atteinte pendant la pression.
  final double pressedScale;

  /// Déclenche un retour haptique léger au tap.
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    final action = onPressed;
    final enabled = action != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => pressed.value = true : null,
        onTapUp: enabled ? (_) => pressed.value = false : null,
        onTapCancel: enabled ? () => pressed.value = false : null,
        onTap: enabled
            ? () {
                if (haptic) AppHaptics.select();
                action();
              }
            : null,
        child: AnimatedScale(
          scale: pressed.value ? pressedScale : 1,
          duration: context.motion(AppDurations.instant),
          curve: AppCurves.standard,
          child: child,
        ),
      ),
    );
  }
}
