import 'package:flutter/widgets.dart';

import 'app_lattice_painter.dart';

/// Motif doré en quadrillage, à superposer à un fond sombre.
class AppLattice extends StatelessWidget {
  /// Crée le motif ; [color] est déjà translucide.
  const AppLattice({required this.color, super.key});

  /// Couleur des traits.
  final Color color;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: AppLatticePainter(color: color),
      size: Size.infinite,
    ),
  );
}
