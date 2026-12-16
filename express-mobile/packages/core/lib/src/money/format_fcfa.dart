/// Formate un montant entier en FCFA : `1350` devient « 1 350 » (espace insécable).
String formatFcfa(int amount) {
  final raw = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(raw[i]);
  }
  return amount < 0 ? '-$buffer' : buffer.toString();
}
