import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'ci_phone_input_formatter.dart';

/// Champ de numéro ivoirien au clavier du téléphone : préfixe pays + numéro formaté.
class AppPhoneField extends HookWidget {
  /// Crée le champ ; [placeholder] s'efface dès le premier chiffre.
  const AppPhoneField({
    required this.value,
    required this.placeholder,
    required this.onChanged,
    this.hasError = false,
    this.enabled = true,
    super.key,
  });

  /// Chiffres saisis (état du Bloc).
  final String value;

  /// Numéro d'exemple affiché en grisé.
  final String placeholder;

  /// Appelé avec le texte saisi (formaté) à chaque frappe.
  final ValueChanged<String> onChanged;

  /// Colore la bordure en erreur.
  final bool hasError;

  /// Désactive la saisie (envoi en cours).
  final bool enabled;

  static const String _prefix = '+225';
  static const double _fieldHeight = 60;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final controller = useTextEditingController(text: formatCiPhone(value));
    useEffect(() {
      if (phoneDigits(controller.text) != value) {
        controller.value = TextEditingValue(
          text: formatCiPhone(value),
          selection: TextSelection.collapsed(
            offset: formatCiPhone(value).length,
          ),
        );
      }
      return null;
    }, [value]);
    final numberStyle = context.text.heading.copyWith(letterSpacing: 0.6);
    return Row(
      children: [
        Container(
          height: _fieldHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          decoration: BoxDecoration(
            color: tokens.surface300,
            borderRadius: AppRadii.xl,
          ),
          alignment: Alignment.center,
          child: Text(_prefix, style: context.text.title),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: AnimatedContainer(
            duration: context.motion(AppDurations.fast),
            curve: AppCurves.standard,
            height: _fieldHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            decoration: BoxDecoration(
              color: tokens.surface200,
              borderRadius: AppRadii.xl,
              border: Border.all(
                color: hasError ? tokens.danger : tokens.brand,
                width: 2,
              ),
            ),
            alignment: Alignment.centerLeft,
            child: TextField(
              controller: controller,
              enabled: enabled,
              autofocus: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: const [CiPhoneInputFormatter()],
              cursorColor: tokens.brand,
              style: numberStyle,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: placeholder,
                hintStyle: numberStyle.copyWith(
                  color: tokens.lineStrong.withValues(alpha: 0.55),
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
