import 'package:flutter/material.dart';

/// Indicateur de chargement circulaire.
class AppSpinner extends StatelessWidget {
  /// Crée un spinner de [size] px, de couleur [color].
  const AppSpinner({required this.color, this.size = 22, super.key});

  /// Couleur du trait.
  final Color color;

  /// Côté du spinner.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CircularProgressIndicator(
      strokeWidth: 2.6,
      strokeCap: StrokeCap.round,
      valueColor: AlwaysStoppedAnimation<Color>(color),
    ),
  );
}
