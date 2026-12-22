import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/entities/job/job_request.dart';
import '../../common/abidjan.dart';

/// Carte du livreur : Abidjan, ou le trajet de la demande / course en cours.
class DispatchMap extends StatelessWidget {
  /// Crée la carte ; [padding] réserve la place des panneaux flottants.
  const DispatchMap({required this.request, required this.padding, super.key});

  /// Demande ou course affichée, ou `null`.
  final JobRequest? request;

  /// Marges de la zone utile.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final job = request;
    final from = job == null
        ? null
        : LatLng(job.pickup.latitude, job.pickup.longitude);
    final to = job == null
        ? null
        : LatLng(job.dropoff.latitude, job.dropoff.longitude);
    return AppMap(
      center: Abidjan.center,
      zoom: Abidjan.cityZoom,
      padding: padding,
      fitPoints: [?from, ?to],
      pins: [
        if (from != null)
          AppMapPin(id: 'pickup', position: from, kind: AppPinKind.pickup),
        if (to != null)
          AppMapPin(id: 'dropoff', position: to, kind: AppPinKind.dropoff),
      ],
      // Tracé routier du serveur ; à défaut, une ligne entre les deux points.
      route: job != null && job.path.length > 1
          ? [for (final p in job.path) LatLng(p.latitude, p.longitude)]
          : [?from, ?to],
    );
  }
}
