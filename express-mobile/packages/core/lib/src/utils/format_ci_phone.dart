import 'phone_digits.dart';

/// Formate un numéro ivoirien à 10 chiffres par paires : « 07 08 09 10 11 ».
///
/// Les chiffres au-delà de 10 sont ignorés ; une saisie partielle est formatée au fil de l'eau.
String formatCiPhone(String input) {
  final digits = phoneDigits(input);
  final cut = digits.length > 10 ? digits.substring(0, 10) : digits;
  final buffer = StringBuffer();
  for (var i = 0; i < cut.length; i++) {
    if (i > 0 && i.isEven) buffer.write(' ');
    buffer.write(cut[i]);
  }
  return buffer.toString();
}
