import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../order/pages/order_route_page.dart';

/// Panneau en verre « Où livrer ? » : point d'entrée de la commande.
class HomeWhereCard extends StatelessWidget {
  /// Crée le panneau.
  const HomeWhereCard({this.onBlocked, super.key});

  /// Si renseigné, une nouvelle commande est impossible : appelé à la place.
  final VoidCallback? onBlocked;

  static const double _fieldHeight = 56;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return AppGlass(
      overMap: true,
      borderRadius: AppRadii.sheet,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.homeWhereTitle, style: context.text.heading),
          const SizedBox(height: AppSpacing.s4),
          AppPressable(
            onPressed: onBlocked ?? () => context.push(OrderRoutePage.path),
            semanticLabel: l10n.homeWherePlaceholder,
            child: Container(
              height: _fieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              decoration: BoxDecoration(
                color: tokens.surface200,
                borderRadius: AppRadii.xl,
              ),
              child: Row(
                children: [
                  Icon(AppIcons.search, color: tokens.accentInk),
                  const SizedBox(width: AppSpacing.s3),
                  Text(
                    l10n.homeWherePlaceholder,
                    style: context.text.bodyMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
