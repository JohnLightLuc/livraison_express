import 'phone_digits.dart';

/// Vrai si [input] contient exactement 10 chiffres (format ivoirien actuel).
bool isValidCiPhone(String input) => phoneDigits(input).length == 10;
