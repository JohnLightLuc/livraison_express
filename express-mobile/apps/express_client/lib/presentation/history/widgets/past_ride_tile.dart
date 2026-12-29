import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/history/past_ride.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/history_status_x.dart';

/// Carte d'une course de l'historique : date, statut, trajet, autre partie et prix.
class PastRideTile extends StatelessWidget {
  /// Crée la carte ; [onPressed] ouvre la course.
  const PastRideTile({required this.ride, required this.onPressed, super.key});

  /// Course affichée.
  final PastRide ride;

  /// Appelé au tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.MMMd(locale).add_Hm().format(ride.createdAt);
    final price = '${formatFcfa(ride.price)} ${l10n.currencyFcfa}';
    final details = [
      if (ride.counterpartName case final name? when name.isNotEmpty)
        l10n.historyWith(name),
      if (ride.myRating case final rating?) l10n.historyRated(rating),
    ].join(l10n.historySeparator);
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: l10n.historyOpen(ride.pickupName, ride.dropoffName),
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: tokens.surface200,
          borderRadius: AppRadii.lg,
          border: Border.all(color: tokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(date, style: context.text.bodySm)),
                AppStatusPill(
                  label: ride.status.label(l10n),
                  tone: ride.status.tone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            AppRouteStops(pickup: ride.pickupName, dropoff: ride.dropoffName),
            const SizedBox(height: AppSpacing.s3),
            Divider(color: tokens.line, height: 1),
            const SizedBox(height: AppSpacing.s3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    details,
                    style: context.text.bodySm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(price, style: context.text.heading),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
