import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../context/app_context_x.dart';
import 'app_vehicle_kind.dart';
import 'app_vehicle_svg.dart';

/// Illustration plate d'un véhicule, aux couleurs du thème.
class AppVehicleIllustration extends StatelessWidget {
  /// Crée l'illustration ; [label] décrit le véhicule (accessibilité).
  const AppVehicleIllustration({
    required this.kind,
    required this.label,
    this.width = 64,
    super.key,
  });

  /// Véhicule.
  final AppVehicleKind kind;

  /// Libellé d'accessibilité.
  final String label;

  /// Largeur ; la hauteur suit le ratio 72 × 52.
  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: SvgPicture.string(
      AppVehicleSvg.of(kind, context.tokens),
      width: width,
      height: width * 52 / 72,
      excludeFromSemantics: true,
    ),
  );
}
