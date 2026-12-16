import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_sizes.dart';
import 'app_blinking_caret.dart';

/// Une case d'un champ de code : chiffre qui apparaît avec un léger zoom.
class AppOtpBox extends StatelessWidget {
  /// Crée une case ; [digit] vide = case non remplie.
  const AppOtpBox({
    required this.digit,
    required this.isActive,
    required this.hasError,
    super.key,
  });

  /// Chiffre affiché (chaîne vide si absent).
  final String digit;

  /// Case en cours de saisie.
  final bool isActive;

  /// Colore la bordure en erreur.
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final border = hasError
        ? tokens.danger
        : isActive
        ? tokens.brand
        : digit.isNotEmpty
        ? tokens.ink
        : tokens.lineStrong;
    return AnimatedContainer(
      duration: context.motion(AppDurations.fast),
      curve: AppCurves.standard,
      height: AppSizes.otpBox,
      decoration: BoxDecoration(
        color: tokens.surface200,
        borderRadius: AppRadii.xl,
        border: Border.all(
          color: border,
          width: isActive || hasError ? 2 : 1.5,
        ),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: context.motion(AppDurations.fast),
          switchInCurve: AppCurves.overshoot,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: digit.isNotEmpty
              ? Text(digit, key: ValueKey(digit), style: context.text.display)
              : isActive
              ? AppBlinkingCaret(
                  key: const ValueKey('caret'),
                  color: tokens.brand,
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}
