import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/ride/driver_offer.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/ride_vehicle_label_x.dart';

/// Livreur de la course : avatar, nom, véhicule et note.
class RideDriverCard extends StatelessWidget {
  /// Crée la carte.
  const RideDriverCard({required this.offer, super.key});

  /// Offre acceptée.
  final DriverOffer offer;

  static const double _avatarSize = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rating = offer.rating.toStringAsFixed(1).replaceAll('.', ',');
    final subtitle =
        '${offer.vehicle.label(l10n)} · ${l10n.offerRating(rating)}';
    return Row(
      children: [
        AppAvatar(initials: offer.initials, size: _avatarSize),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(offer.driverName, style: context.text.label),
              Text(subtitle, style: context.text.bodySm),
            ],
          ),
        ),
      ],
    );
  }
}
