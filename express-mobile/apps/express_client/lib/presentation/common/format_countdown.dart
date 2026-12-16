/// Formate [seconds] en « m:ss » : 30 devient « 0:30 ».
String formatCountdown(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}
