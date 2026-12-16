import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'app_pin_kind.dart';

/// Repère de la carte : identifiant, position et type.
class AppMapPin {
  /// Crée un repère.
  const AppMapPin({
    required this.id,
    required this.position,
    required this.kind,
  });

  /// Identifiant unique sur la carte.
  final String id;

  /// Position.
  final LatLng position;

  /// Type, qui détermine l'icône.
  final AppPinKind kind;
}
