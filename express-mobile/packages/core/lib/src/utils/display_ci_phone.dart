import 'format_ci_phone.dart';
import 'phone_digits.dart';

/// Numéro du serveur ou du répertoire, prêt à lire : « +2250708091011 » devient « 07 08 09 10 11 ».
///
/// Un numéro court ou étranger est rendu tel quel.
String displayCiPhone(String phone) {
  final raw = phoneDigits(phone);
  // « +… » ou « 00… » : numéro international, ivoirien seulement après 225.
  final international = phone.trim().startsWith('+') || raw.startsWith('00');
  final digits = raw.startsWith('00') ? raw.substring(2) : raw;
  if (digits.length == 13 && digits.startsWith('225')) {
    return formatCiPhone(digits.substring(3));
  }
  return digits.length == 10 && !international ? formatCiPhone(digits) : phone;
}
