import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../atoms/app_icons.dart';
import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_toast_tone.dart';

/// Carte de toast : glisse depuis le haut, reste visible, puis disparaît.
class AppToastCard extends HookWidget {
  /// Crée la carte ; [onDone] est appelé une fois la sortie terminée.
  const AppToastCard({
    required this.message,
    required this.tone,
    required this.onDone,
    super.key,
  });

  /// Message affiché.
  final String message;

  /// Tonalité.
  final AppToastTone tone;

  /// Appelé quand le toast a fini de disparaître.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduce = context.reduceMotion;
    final controller = useAnimationController(duration: AppDurations.base);
    useEffect(() {
      var cancelled = false;
      controller.forward();
      final timer = Timer(AppDurations.toast, () async {
        if (cancelled) return;
        await controller.reverse();
        if (!cancelled) onDone();
      });
      return () {
        cancelled = true;
        timer.cancel();
      };
    }, [reduce]);
    final curved = CurvedAnimation(
      parent: controller,
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.exit,
    );
    final (background, foreground, icon) = switch (tone) {
      AppToastTone.neutral => (tokens.ink, tokens.surface100, AppIcons.info),
      AppToastTone.success => (
        tokens.brand,
        tokens.onBrand,
        AppIcons.checkCircle,
      ),
      AppToastTone.error => (
        tokens.danger,
        tokens.surface100,
        AppIcons.warning,
      ),
    };
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.6),
                end: Offset.zero,
              ).animate(curved),
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: background,
                  borderRadius: AppRadii.xl,
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                      vertical: AppSpacing.s3,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: foreground),
                        const SizedBox(width: AppSpacing.s3),
                        Flexible(
                          child: Text(
                            message,
                            style: context.text.label.copyWith(
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
