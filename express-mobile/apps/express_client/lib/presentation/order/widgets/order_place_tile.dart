import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/place_suggestion.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/format_distance.dart';
import '../../common/place_kind_x.dart';
import 'highlighted_title.dart';

/// Ligne d'un lieu proposé : icône de catégorie, nom mis en valeur, précision et distance.
class OrderPlaceTile extends StatelessWidget {
  /// Crée la ligne.
  const OrderPlaceTile({
    required this.place,
    required this.onPressed,
    super.key,
  });

  /// Lieu affiché.
  final PlaceSuggestion place;

  /// Appelé au tap.
  final VoidCallback onPressed;

  static const double _iconBox = 40;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final distance = place.distanceMeters;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: place.title,
      pressedScale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.surface300,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: _iconBox,
                child: Icon(place.kind.icon, size: 20, color: tokens.inkMuted),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightedTitle(title: place.title, matches: place.matches),
                  if (place.subtitle.isNotEmpty)
                    Text(
                      place.subtitle,
                      style: context.text.bodySm,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (distance != null) ...[
              const SizedBox(width: AppSpacing.s3),
              Text(formatDistance(l10n, distance), style: context.text.bodySm),
            ],
          ],
        ),
      ),
    );
  }
}
