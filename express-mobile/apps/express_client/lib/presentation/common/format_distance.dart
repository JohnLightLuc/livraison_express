import '../../l10n/generated/app_localizations.dart';

/// Distance lisible : « 850 m » sous le kilomètre, « 2,5 km » au-delà.
String formatDistance(AppLocalizations l10n, int meters) {
  if (meters < 1000) return l10n.distanceMeters(meters);
  final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
  return l10n.distanceKm(km);
}
