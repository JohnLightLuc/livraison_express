import 'package:core/core.dart';
import 'package:flutter/services.dart';

/// Formate la saisie d'un numéro ivoirien en groupes de 2 chiffres (10 au plus).
class CiPhoneInputFormatter extends TextInputFormatter {
  /// Crée le formateur.
  const CiPhoneInputFormatter();

  /// Nombre de chiffres d'un numéro.
  static const int maxDigits = 10;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = phoneDigits(newValue.text);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final text = formatCiPhone(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
