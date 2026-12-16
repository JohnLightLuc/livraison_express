import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../context/app_context_x.dart';
import 'app_illustration_kind.dart';
import 'app_illustration_svg.dart';

/// Scène illustrée plate, aux couleurs du thème (clair ou sombre).
class AppIllustration extends StatelessWidget {
  /// Crée l'illustration ; [label] la décrit pour l'accessibilité.
  const AppIllustration({
    required this.kind,
    required this.label,
    this.width = 180,
    super.key,
  });

  /// Scène à dessiner.
  final AppIllustrationKind kind;

  /// Libellé d'accessibilité.
  final String label;

  /// Largeur ; la hauteur suit le ratio 160 × 120.
  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: SvgPicture.string(
      AppIllustrationSvg.of(kind, context.tokens),
      width: width,
      height: width * 120 / 160,
      excludeFromSemantics: true,
    ),
  );
}
