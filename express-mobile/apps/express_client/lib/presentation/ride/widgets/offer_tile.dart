import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/ride/driver_offer.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/ride_vehicle_label_x.dart';

/// Offre d'un livreur : identité, véhicule, délai, prix et bouton d'acceptation.
class OfferTile extends StatelessWidget {
  /// Crée la ligne ; [isCounter] signale un prix supérieur à l'offre du client.
  const OfferTile({
    required this.offer,
    required this.isCounter,
    required this.onAccept,
    super.key,
  });

  /// Offre affichée.
  final DriverOffer offer;

  /// Vrai si le livreur demande plus que le prix proposé.
  final bool isCounter;

  /// Appelé quand le client accepte.
  final VoidCallback onAccept;

  static const double _avatarSize = 44;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final rating = offer.rating.toStringAsFixed(1).replaceAll('.', ',');
    final summary =
        '${l10n.offerRating(rating)} · ${offer.vehicle.label(l10n)}';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: tokens.surface200,
        borderRadius: AppRadii.lg,
        border: Border.all(color: tokens.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppAvatar(initials: offer.initials, size: _avatarSize),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.driverName, style: context.text.label),
                    Text(summary, style: context.text.bodySm),
                    Text(
                      l10n.offerEta(offer.etaMinutes),
                      style: context.text.bodySm,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.offerPrice(formatFcfa(offer.price)),
                    style: context.text.title.copyWith(
                      color: isCounter ? tokens.accentInk : tokens.brand,
                    ),
                  ),
                  if (isCounter)
                    Text(
                      l10n.offerCounter,
                      style: context.text.caption.copyWith(
                        color: tokens.accentInk,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          AppButton(
            label: l10n.offerAccept,
            variant: AppButtonVariant.accent,
            onPressed: onAccept,
          ),
        ],
      ),
    );
  }
}
