import 'package:flutter/widgets.dart';

/// Calque d'une scène qui défile à sa propre vitesse pendant le glissement d'une page.
///
/// [delta] vaut `index - page` : 0 quand la page est au centre, 1 quand elle est
/// entièrement à droite. [depth] règle la vitesse relative : 0 = avec la page,
/// positif = en retard (arrière-plan), négatif = en avance (premier plan).
class AppParallaxLayer extends StatelessWidget {
  /// Crée le calque.
  const AppParallaxLayer({
    required this.delta,
    required this.child,
    this.depth = 0,
    this.fade = false,
    this.axis = Axis.horizontal,
    super.key,
  });

  /// Écart de la page au centre (`index - page`).
  final double delta;

  /// Décalage relatif à la vitesse de la page.
  final double depth;

  /// Vrai pour estomper le calque quand la page s'éloigne.
  final bool fade;

  /// Sens du défilement de la page.
  final Axis axis;

  /// Contenu du calque.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shift =
        delta * depth * (axis == Axis.vertical ? size.height : size.width);
    final moved = Transform.translate(
      offset: axis == Axis.vertical ? Offset(0, shift) : Offset(shift, 0),
      child: child,
    );
    if (!fade) return moved;
    return Opacity(
      opacity: (1 - delta.abs() * 1.2).clamp(0.0, 1.0),
      child: moved,
    );
  }
}
