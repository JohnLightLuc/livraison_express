/// Masque un numéro de 10 chiffres : `0708091011` devient « +225 07 •• •• •• 11 ».
String maskPhone(String digits) {
  if (digits.length != 10) return digits;
  return '+225 ${digits.substring(0, 2)} •• •• •• ${digits.substring(8)}';
}
