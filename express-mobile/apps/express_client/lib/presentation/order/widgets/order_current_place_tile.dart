import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Ligne « Ma position » proposée quand on choisit le lieu de retrait.
class OrderCurrentPlaceTile extends StatelessWidget {
  /// Crée la ligne ; [address] est l'adresse de la position, si elle est connue.
  const OrderCurrentPlaceTile({
    required this.address,
    required this.onPressed,
    this.isLoading = false,
    this.selected = false,
    super.key,
  });

  /// Vrai pendant la recherche de la position.
  final bool isLoading;

  /// Vrai si la position est déjà le lieu de retrait.
  final bool selected;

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
      onPressed: isLoading ? null : onPressed,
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
                child: Center(
                  child: isLoading
                      ? AppSpinner(color: tokens.brand, size: AppSizes.iconSm)
                      : Icon(
                          AppIcons.locate,
                          size: AppSizes.iconSm,
                          color: tokens.brand,
                        ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.orderMyPosition, style: context.text.label),
                  if (isLoading)
                    Text(l10n.orderLocating, style: context.text.bodySm)
                  else if (address.isNotEmpty)
                    Text(address, style: context.text.bodySm),
                ],
              ),
            ),
            if (selected)
              Icon(AppIcons.check, size: AppSizes.iconSm, color: tokens.brand),
          ],
        ),
      ),
    );
  }
}
