import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_spacing.dart';
import 'app_icons.dart';
import 'app_pressable.dart';
import 'app_spinner.dart';

/// Champ d'adresse sans bordure : icône, texte, croix d'effacement.
///
/// À poser dans un `AppMenuGroup` ; à la prise de focus, le texte est
/// sélectionné en entier pour être remplacé d'une frappe.
class AppAddressField extends HookWidget {
  /// Crée le champ ; [clearLabel] décrit la croix (accessibilité).
  const AppAddressField({
    required this.controller,
    required this.icon,
    required this.hintText,
    required this.clearLabel,
    required this.onChanged,
    this.onFocused,
    this.onCleared,
    this.iconColor,
    this.textInputAction = TextInputAction.search,
    this.isLoading = false,
    super.key,
  });

  /// Contrôleur du texte.
  final TextEditingController controller;

  /// Icône de gauche.
  final IconData icon;

  /// Couleur de l'icône ; [AppTokens.inkMuted] par défaut.
  final Color? iconColor;

  /// Texte d'aide quand le champ est vide.
  final String hintText;

  /// Libellé d'accessibilité de la croix.
  final String clearLabel;

  /// Appelé à chaque frappe.
  final ValueChanged<String> onChanged;

  /// Appelé quand le champ prend le focus.
  final VoidCallback? onFocused;

  /// Appelé après l'effacement par la croix.
  final VoidCallback? onCleared;

  /// Action du clavier.
  final TextInputAction textInputAction;

  /// Vrai pendant un chargement (ex. localisation) : un spinner remplace l'icône.
  final bool isLoading;

  static const double _icon = 22;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final focusNode = useFocusNode();
    useListenable(controller);
    useListenable(focusNode);
    useEffect(() {
      void gained() {
        if (!focusNode.hasFocus) return;
        controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        );
        onFocused?.call();
      }

      focusNode.addListener(gained);
      return () => focusNode.removeListener(gained);
    }, [focusNode]);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Row(
        children: [
          SizedBox.square(
            dimension: _icon,
            child: AnimatedSwitcher(
              duration: context.motion(AppDurations.fast),
              child: isLoading
                  ? Padding(
                      key: const ValueKey('loading'),
                      padding: const EdgeInsets.all(AppSpacing.s1 / 2),
                      child: AppSpinner(
                        color: iconColor ?? tokens.brand,
                        size: _icon - AppSpacing.s1,
                      ),
                    )
                  : Icon(
                      icon,
                      key: ValueKey(icon),
                      size: _icon,
                      color: iconColor ?? tokens.inkMuted,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: textInputAction,
              cursorColor: tokens.brand,
              style: context.text.label,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: context.text.label.copyWith(color: tokens.inkMuted),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s4,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
          if (controller.text.isNotEmpty && focusNode.hasFocus)
            AppPressable(
              semanticLabel: clearLabel,
              onPressed: () {
                controller.clear();
                onChanged('');
                onCleared?.call();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s2),
                child: Icon(AppIcons.close, size: 20, color: tokens.inkMuted),
              ),
            ),
        ],
      ),
    );
  }
}
