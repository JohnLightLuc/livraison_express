/// Durées d'animation : aucune durée brute dans les apps.
abstract final class AppDurations {
  /// Retour tactile (pression d'un bouton).
  static const Duration instant = Duration(milliseconds: 120);

  /// Micro-interaction (couleur, bordure).
  static const Duration fast = Duration(milliseconds: 180);

  /// Transition standard d'un composant.
  static const Duration base = Duration(milliseconds: 280);

  /// Entrée d'un élément ou d'une feuille.
  static const Duration slow = Duration(milliseconds: 460);

  /// Transition de page.
  static const Duration page = Duration(milliseconds: 380);

  /// Décalage entre deux éléments d'une entrée en cascade.
  static const Duration stagger = Duration(milliseconds: 70);

  /// Secousse d'erreur.
  static const Duration shake = Duration(milliseconds: 420);

  /// Durée d'affichage d'un toast.
  static const Duration toast = Duration(milliseconds: 3200);

  /// Tour complet d'un indicateur de chargement ou d'un balayage.
  static const Duration loop = Duration(milliseconds: 1200);

  /// Cycle lent (flottement décoratif).
  static const Duration float = Duration(milliseconds: 4800);

  /// Tracé d'un itinéraire qui se dessine sur la carte.
  static const Duration routeDraw = Duration(milliseconds: 1800);

  /// Boucle d'une scène d'introduction (anneaux, trajet, pièces).
  static const Duration sceneLoop = Duration(milliseconds: 3600);
}
