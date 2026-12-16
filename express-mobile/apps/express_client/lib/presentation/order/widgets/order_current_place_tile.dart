import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Ligne « Ma position » proposée quand on choisit le lieu de retrait.
class OrderCurrentPlaceTile extends StatelessWidget {
  /// Crée la ligne ; [address] est l'adresse de la position, si elle est connue.
  const OrderCurrentPlaceTile({
    required this.address,
    required this.onPressed,
    super.key,
  });

  /// Adresse de la position actuelle.
  final String address;

  /// Appelé au tap.
  final VoidCallback onPressed;

  static const double _iconBox = 40;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: l10n.orderMyPosition,
      pressedScale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.brandTint,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: _iconBox,
                child: Icon(AppIcons.locate, size: 20, color: tokens.brand),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.orderMyPosition, style: context.text.label),
                  if (address.isNotEmpty)
                    Text(address, style: context.text.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
