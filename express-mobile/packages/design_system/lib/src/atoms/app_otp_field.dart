import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../tokens/app_spacing.dart';
import 'app_otp_box.dart';
import 'app_shake.dart';

/// Champ de code à usage unique : cases animées, clavier numérique du téléphone,
/// remplissage automatique du SMS et secousse en cas d'erreur.
class AppOtpField extends HookWidget {
  /// Crée un champ de code de [length] cases.
  const AppOtpField({
    required this.code,
    required this.onChanged,
    this.length = 4,
    this.hasError = false,
    this.errorTick = 0,
    this.enabled = true,
    super.key,
  });

  /// Chiffres saisis (état du Bloc).
  final String code;

  /// Appelé avec le code saisi à chaque frappe.
  final ValueChanged<String> onChanged;

  /// Nombre de cases.
  final int length;

  /// Colore les cases en erreur.
  final bool hasError;

  /// Compteur d'erreurs : chaque incrément déclenche une secousse.
  final int errorTick;

  /// Désactive la saisie (vérification en cours).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: code);
    final focusNode = useFocusNode();
    useEffect(() {
      if (controller.text != code) {
        controller.value = TextEditingValue(
          text: code,
          selection: TextSelection.collapsed(offset: code.length),
        );
      }
      return null;
    }, [code]);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focusNode.requestFocus,
      child: Stack(
        children: [
          AppShake(
            trigger: errorTick,
            child: Row(
              children: [
                for (var i = 0; i < length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppOtpBox(
                      digit: i < code.length ? code[i] : '',
                      isActive: i == code.length,
                      hasError: hasError,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Champ réel invisible : il reçoit le clavier et l'autofill du SMS.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                autofocus: true,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(length),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
