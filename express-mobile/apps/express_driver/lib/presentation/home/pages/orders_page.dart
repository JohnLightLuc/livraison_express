import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Courses du livreur (module à venir : état vide pour l'instant).
class OrdersPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/orders';

  /// Crée l'écran.
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.tokens.surface100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s5),
              Text(l10n.ordersTitle, style: context.text.display),
              Expanded(
                child: AppEmptyState(
                  illustration: AppIllustrationKind.orders,
                  title: l10n.ordersEmpty,
                  hint: l10n.ordersEmptyHint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
