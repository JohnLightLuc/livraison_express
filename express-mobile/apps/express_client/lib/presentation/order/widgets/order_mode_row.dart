import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/delivery_mode.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/delivery_mode_label_x.dart';

/// Les trois modes de livraison côte à côte.
class OrderModeRow extends StatelessWidget {
  /// Crée la rangée.
  const OrderModeRow({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Mode choisi.
  final DeliveryMode selected;

  /// Appelé quand un mode est choisi.
  final ValueChanged<DeliveryMode> onSelected;

  static const double _illustrationWidth = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        for (final mode in DeliveryMode.values) ...[
          if (mode != DeliveryMode.values.first)
            const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: AppChoiceCard(
              label: mode.label(l10n),
              caption: '${mode.eta(l10n)}\n${mode.priceDelta(l10n)}',
              selected: mode == selected,
              onPressed: () => onSelected(mode),
              illustration: AppIllustration(
                kind: mode.illustration,
                label: mode.label(l10n),
                width: _illustrationWidth,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
