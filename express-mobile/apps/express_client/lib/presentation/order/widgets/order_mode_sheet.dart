import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/delivery_mode.dart';
import '../../../l10n/l10n_x.dart';
import 'order_mode_row.dart';

/// Contenu du panneau bas « Mode de livraison ».
class OrderModeSheet extends StatelessWidget {
  /// Crée le panneau.
  const OrderModeSheet({
    required this.selected,
    required this.onSelected,
    this.modes = DeliveryMode.values,
    super.key,
  });

  /// Modes proposés.
  final List<DeliveryMode> modes;

  /// Mode courant.
  final DeliveryMode selected;

  /// Appelé quand un mode est choisi.
  final ValueChanged<DeliveryMode> onSelected;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.orderModeSheetTitle, style: context.text.heading),
          const SizedBox(height: AppSpacing.s4),
          OrderModeRow(
            selected: selected,
            onSelected: onSelected,
            modes: modes,
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
      ),
    ),
  );
}
