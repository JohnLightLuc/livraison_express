import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/history/past_ride.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/history_status_x.dart';

/// Détail d'une course terminée : trajet, date, prix, autre partie et note.
class PastRideSheet extends StatelessWidget {
  /// Crée la fiche.
  const PastRideSheet({required this.ride, super.key});

  /// Course affichée.
  final PastRide ride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMMd(locale).add_Hm().format(ride.createdAt);
    final price = '${formatFcfa(ride.price)} ${l10n.currencyFcfa}';
    final rating = ride.myRating;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.gutter,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.historyDetailsTitle,
                    style: context.text.heading,
                  ),
                ),
                AppStatusPill(
                  label: ride.status.label(l10n),
                  tone: ride.status.tone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppRouteStops(pickup: ride.pickupName, dropoff: ride.dropoffName),
            const SizedBox(height: AppSpacing.s4),
            AppInfoRow(label: l10n.historyDate, value: date),
            AppInfoRow(label: l10n.historyPrice, value: price),
            if (ride.counterpartName case final name? when name.isNotEmpty)
              AppInfoRow(label: l10n.historyClient, value: name),
            if (rating != null) ...[
              const SizedBox(height: AppSpacing.s3),
              Text(l10n.historyMyRating, style: context.text.label),
              AppRatingInput(
                value: rating,
                onChanged: null,
                starLabel: l10n.ratingStar,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
