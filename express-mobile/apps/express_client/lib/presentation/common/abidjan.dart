import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Repères géographiques d'Abidjan.
abstract final class Abidjan {
  /// Centre de la carte par défaut.
  static const LatLng center = LatLng(5.345, -4.024);

  /// Zoom d'ensemble de l'agglomération.
  static const double cityZoom = 12.2;
}
