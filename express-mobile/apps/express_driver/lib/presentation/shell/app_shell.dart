import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n_x.dart';

/// Coque de navigation : onglets conservés + barre flottante en verre liquide.
class AppShell extends StatelessWidget {
  /// Crée la coque autour de [navigationShell].
  const AppShell({required this.navigationShell, super.key});

  /// État de navigation par branche.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppGlassNavBar(
        overMap: navigationShell.currentIndex == 0,
        currentIndex: navigationShell.currentIndex,
        items: [
          AppNavItem(icon: AppIcons.map, label: l10n.navHome),
          AppNavItem(icon: AppIcons.receipt, label: l10n.navOrders),
          AppNavItem(icon: AppIcons.wallet, label: l10n.navEarnings),
          AppNavItem(icon: AppIcons.user, label: l10n.navAccount),
        ],
        onChanged: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
