import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/entities/order/geo_point.dart';
import '../../../domain/entities/order/place.dart';
import '../../common/abidjan.dart';

/// Carte du trajet : repères de départ et d'arrivée, tracé, cadrage automatique.
class OrderRouteMap extends StatelessWidget {
  /// Crée la carte.
  const OrderRouteMap({
    required this.pickup,
    required this.dropoff,
    this.path = const [],
    this.driver,
    this.padding = EdgeInsets.zero,
    this.interactive = true,
    this.fitMargin = 64,
    super.key,
  });

  /// Lieu de retrait.
  final Place? pickup;

  /// Lieu de livraison.
  final Place? dropoff;

  /// Tracé du trajet (vide : aucun trait).
  final List<GeoPoint> path;

  /// Position du livreur, si la course est en cours.
  final GeoPoint? driver;

  /// Marges de la zone utile (sous les panneaux flottants).
  final EdgeInsets padding;

  /// Vrai si l'utilisateur peut déplacer la carte.
  final bool interactive;

  /// Marge autour du trajet cadré, en pixels.
  final double fitMargin;

  @override
  Widget build(BuildContext context) {
    final from = pickup;
    final to = dropoff;
    final line = [for (final p in path) LatLng(p.latitude, p.longitude)];
    final fit = line.length > 1
        ? line
        : [
            if (from != null) LatLng(from.latitude, from.longitude),
            if (to != null) LatLng(to.latitude, to.longitude),
          ];
    return AppMap(
      center: Abidjan.center,
      zoom: Abidjan.cityZoom,
      padding: padding,
      interactive: interactive,
      fitMargin: fitMargin,
      fitPoints: fit,
      pins: [
        if (driver != null)
          AppMapPin(
            id: 'driver',
            position: LatLng(driver!.latitude, driver!.longitude),
            kind: AppPinKind.driver,
          ),
        if (from != null)
          AppMapPin(
            id: 'pickup',
            position: LatLng(from.latitude, from.longitude),
            kind: AppPinKind.pickup,
          ),
        if (to != null)
          AppMapPin(
            id: 'dropoff',
            position: LatLng(to.latitude, to.longitude),
            kind: AppPinKind.dropoff,
          ),
      ],
      route: line,
    );
  }
}
