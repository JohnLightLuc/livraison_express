import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_sizes.dart';
import '../tokens/app_spacing.dart';

/// Champ de texte avec libellé, bordure animée au focus et erreur animée.
class AppTextField extends HookWidget {
  /// Crée un champ.
  const AppTextField({
    required this.label,
    this.hintText,
    this.errorText,
    this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onChanged,
    this.enabled = true,
    this.onFocused,
    super.key,
  });

  /// Libellé affiché au-dessus du champ.
  final String label;

  /// Texte d'exemple.
  final String? hintText;

  /// Message d'erreur ; `null` = pas d'erreur.
  final String? errorText;

  /// Contrôleur de saisie (optionnel).
  final TextEditingController? controller;

  /// Type de clavier.
  final TextInputType? keyboardType;

  /// Capitalisation automatique.
  final TextCapitalization textCapitalization;

  /// Action du clavier.
  final TextInputAction? textInputAction;

  /// Appelé à chaque modification.
  final ValueChanged<String>? onChanged;

  /// Champ actif.
  final bool enabled;

  /// Appelé quand le champ prend le focus.
  final VoidCallback? onFocused;

  @override
  Widget build(BuildContext context) {
    final focusNode = useFocusNode();
    useListenable(focusNode);
    useEffect(() {
      void notify() {
        if (focusNode.hasFocus) onFocused?.call();
      }

      focusNode.addListener(notify);
      return () => focusNode.removeListener(notify);
    }, [focusNode]);
    final tokens = context.tokens;
    final hasError = errorText != null;
    final borderColor = hasError
        ? tokens.danger
        : focusNode.hasFocus
        ? tokens.focus
        : tokens.lineStrong;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: context.text.caption),
        const SizedBox(height: AppSpacing.s2),
        AnimatedContainer(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.standard,
          height: AppSizes.field,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          decoration: BoxDecoration(
            color: tokens.surface200,
            borderRadius: AppRadii.lg,
            border: Border.all(
              color: borderColor,
              width: focusNode.hasFocus || hasError ? 2 : 1.5,
            ),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            onChanged: onChanged,
            style: context.text.body,
            cursorColor: tokens.focus,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: context.text.bodyMuted.copyWith(
                color: tokens.lineStrong.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: context.motion(AppDurations.fast),
          curve: AppCurves.emphasized,
          alignment: Alignment.topLeft,
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s2),
                  child: Text(
                    errorText!,
                    style: context.text.bodySm.copyWith(color: tokens.danger),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
