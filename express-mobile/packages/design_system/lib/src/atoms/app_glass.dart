import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../tokens/app_radii.dart';

/// Surface en verre liquide (réfraction, reflet, liseré), façon iOS 26.
///
/// [overMap] doit être vrai quand le fond est une carte (vue native) : le verre
/// retombe alors sur un flou classique, seul rendu possible sur une vue native.
class AppGlass extends StatelessWidget {
  /// Crée une surface en verre.
  const AppGlass({
    required this.child,
    this.borderRadius = AppRadii.pill,
    this.overMap = false,
    this.padding,
    super.key,
  });

  /// Contenu.
  final Widget child;

  /// Rayon des coins.
  final BorderRadius borderRadius;

  /// Vrai si le fond est une carte.
  final bool overMap;

  /// Marge intérieure.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => GlassContainer(
    useOwnLayer: true,
    padding: padding,
    platformViewBackdrop: overMap,
    shape: LiquidRoundedSuperellipse(borderRadius: borderRadius.topLeft.x),
    child: child,
  );
}
