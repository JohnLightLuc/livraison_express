import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/place_suggestion.dart';

/// Ligne d'un lieu proposé : nom et commune.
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: place.title,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: Row(
          children: [
            Icon(AppIcons.mapPin, color: tokens.accentInk),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.title, style: context.text.label),
                  Text(place.subtitle, style: context.text.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
