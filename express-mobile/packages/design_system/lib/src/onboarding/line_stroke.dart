import 'dart:ui';

/// Un trait d'une illustration au trait : forme, couleur et moment où il se dessine.
class LineStroke {
  /// Crée un trait ; [start] et [end] (de 0 à 1) bornent sa phase de tracé.
  const LineStroke({
    required this.build,
    required this.color,
    this.width = 3.5,
    this.start = 0,
    this.end = 1,
    this.dash = false,
  });

  /// Construit le chemin pour une zone de [Size] ; `phase` (0 à 1) boucle en continu.
  final Path Function(Size size, double phase) build;

  /// Couleur du trait.
  final Color color;

  /// Épaisseur du trait.
  final double width;

  /// Début du tracé dans la progression globale.
  final double start;

  /// Fin du tracé dans la progression globale.
  final double end;

  /// Vrai pour un trait en pointillés qui défilent (trajet).
  final bool dash;
}
