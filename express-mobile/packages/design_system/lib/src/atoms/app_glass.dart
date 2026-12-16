import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';

/// Surface en verre liquide (réfraction, reflet, liseré) à fond presque opaque.
///
/// Le fond opaque garde le texte lisible en plein soleil : le verre ne se voit
/// que sur le contour et le reflet. [overMap] doit être vrai quand le fond est
/// une carte (vue native) : le verre retombe alors sur un flou classique.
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

  /// Opacité du fond : assez haute pour un contraste franc sur n'importe quelle carte.
  static const double bodyOpacity = 0.93;

  @override
  Widget build(BuildContext context) => GlassContainer(
    useOwnLayer: true,
    platformViewBackdrop: overMap,
    shape: LiquidRoundedSuperellipse(borderRadius: borderRadius.topLeft.x),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.tokens.surface100.withValues(alpha: bodyOpacity),
        borderRadius: borderRadius,
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    ),
  );
}
