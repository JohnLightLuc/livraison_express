import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../atoms/app_glass.dart';
import '../context/app_context_x.dart';
import 'app_nav_item.dart';

/// Barre d'onglets flottante en verre liquide, avec lentille animée sous l'onglet actif.
class AppGlassNavBar extends StatelessWidget {
  /// Crée la barre ; [overMap] si l'onglet courant a une carte en fond.
  const AppGlassNavBar({
    required this.items,
    required this.currentIndex,
    required this.onChanged,
    this.overMap = false,
    super.key,
  });

  /// Onglets.
  final List<AppNavItem> items;

  /// Index de l'onglet courant.
  final int currentIndex;

  /// Appelé avec l'index choisi.
  final ValueChanged<int> onChanged;

  /// Vrai si le fond est une carte (vue native).
  final bool overMap;

  static const double _barHeight = 62;
  static const double _horizontalPadding = 20;
  static const double _verticalPadding = 8;
  static const double _iosHomeIndicatorShare = 0.35;
  static const double _iconSize = 24;
  static const double _labelSize = 11;

  /// Remontée de la barre au-dessus du bord de l'écran : près de l'indicateur
  /// d'accueil sur iOS, au-dessus de la barre système sur Android.
  static double _lift(BuildContext context) {
    // Lu sur la vue elle-même : le MediaQuery du corps d'un Scaffold est modifié.
    final view = View.of(context);
    final safeBottom = view.viewPadding.bottom / view.devicePixelRatio;
    return defaultTargetPlatform == TargetPlatform.iOS
        ? safeBottom * _iosHomeIndicatorShare
        : safeBottom;
  }

  /// Hauteur occupée par la barre depuis le bord bas de l'écran : à utiliser
  /// pour poser un panneau flottant juste au-dessus.
  static double occupiedHeight(BuildContext context) =>
      _barHeight + 2 * _verticalPadding + _lift(context);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    // iOS : la barre se loge près de l'indicateur d'accueil. Android : elle doit
    // passer entièrement au-dessus de la barre de navigation système.
    final lift = _lift(context);
    return Padding(
      padding: EdgeInsets.only(bottom: lift),
      child: GlassTabBar.bottom(
        selectedIndex: currentIndex,
        onTabSelected: onChanged,
        barHeight: _barHeight,
        horizontalPadding: _horizontalPadding,
        verticalPadding: _verticalPadding,
        iconSize: _iconSize,
        labelFontSize: _labelSize,
        selectedIconColor: tokens.brand,
        unselectedIconColor: tokens.inkMuted,
        selectedLabelColor: tokens.brand,
        unselectedLabelColor: tokens.inkMuted,
        indicatorColor: tokens.brand.withValues(alpha: 0.2),
        settings: LiquidGlassSettings(
          glassColor: tokens.surface100.withValues(alpha: AppGlass.bodyOpacity),
        ),
        platformViewBackdrop: overMap,
        // Lentille d'interaction désactivée : sur Android elle retourne icônes et libellés.
        indicatorLens: IndicatorLensOptics.disabled,
        magnification: 1,
        interactionBehavior: GlassInteractionBehavior.glowOnly,
        tabs: [
          for (final item in items)
            GlassTab(
              icon: Icon(item.icon),
              label: item.label,
              semanticLabel: item.label,
            ),
        ],
      ),
    );
  }
}
