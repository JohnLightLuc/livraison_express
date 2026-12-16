import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../bloc/order_state.dart';
import 'order_route_map.dart';

/// Aperçu fixe du trajet (carte arrondie) en tête des écrans du parcours.
class OrderMapPreview extends StatelessWidget {
  /// Crée l'aperçu.
  const OrderMapPreview({required this.state, super.key});

  /// État de la commande.
  final OrderState state;

  static const double _height = 150;
  static const double _fitMargin = 28;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadii.xl,
    child: SizedBox(
      height: _height,
      child: OrderRouteMap(
        pickup: state.pickup,
        dropoff: state.dropoff,
        path: state.quote?.path ?? const [],
        interactive: false,
        fitMargin: _fitMargin,
      ),
    ),
  );
}
