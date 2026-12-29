import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/history/past_ride.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/history_status_x.dart';

/// Carte « Course en cours » de l'accueil : un appui rouvre le suivi.
class HomeActiveRideCard extends StatelessWidget {
  /// Crée la carte.
  const HomeActiveRideCard({
    required this.ride,
    required this.onPressed,
    super.key,
  });

  /// Course en cours.
  final PastRide ride;

  /// Appelé au tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: l10n.homeActiveRideOpen,
      pressedScale: 0.98,
      child: AppGlass(
        overMap: true,
        borderRadius: AppRadii.sheet,
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeActiveRideTitle,
                    style: context.text.heading,
                  ),
                ),
                AppStatusPill(
                  label: ride.status.label(l10n),
                  tone: ride.status.tone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            AppRouteStops(pickup: ride.pickupName, dropoff: ride.dropoffName),
            const SizedBox(height: AppSpacing.s3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeActiveRideHint,
                    style: context.text.bodySm,
                  ),
                ),
                Icon(AppIcons.next, color: context.tokens.inkMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
