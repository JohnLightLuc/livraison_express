import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Liste des courses du client (module à venir : état vide pour l'instant).
class OrdersPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/orders';

  /// Crée l'écran.
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tokens.surface100,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.s5),
            Text(context.l10n.ordersTitle, style: context.text.display),
            Expanded(
              child: AppEmptyState(
                illustration: AppIllustrationKind.orders,
                title: context.l10n.ordersEmpty,
                hint: context.l10n.ordersEmptyHint,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
