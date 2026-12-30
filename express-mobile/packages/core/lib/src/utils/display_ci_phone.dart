import 'format_ci_phone.dart';
import 'phone_digits.dart';

/// Numéro du serveur ou du répertoire, prêt à lire : « +2250708091011 » devient « 07 08 09 10 11 ».
///
/// Un numéro court ou étranger est rendu tel quel.
String displayCiPhone(String phone) {
  final digits = phoneDigits(phone).replaceFirst(RegExp('^00'), '');
  if (digits.length == 13 && digits.startsWith('225')) {
    return formatCiPhone(digits.substring(3));
  }
  return digits.length == 10 && !phone.trim().startsWith('+')
      ? formatCiPhone(digits)
      : phone;
}
