import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Départ et arrivée d'une course, sur deux lignes avec repères.
class JobRouteSummary extends StatelessWidget {
  /// Crée le résumé.
  const JobRouteSummary({
    required this.pickupName,
    required this.dropoffName,
    super.key,
  });

  /// Nom du retrait.
  final String pickupName;

  /// Nom de la livraison.
  final String dropoffName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final pickup = '${l10n.jobPickupLabel} · $pickupName';
    final dropoff = '${l10n.jobDropoffLabel} · $dropoffName';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              AppIcons.circle,
              size: AppSizes.icon * 0.8,
              color: tokens.brand,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: Text(pickup, style: context.text.label)),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        Row(
          children: [
            Icon(
              AppIcons.mapPin,
              size: AppSizes.icon * 0.8,
              color: tokens.accentInk,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: Text(dropoff, style: context.text.label)),
          ],
        ),
      ],
    );
  }
}
