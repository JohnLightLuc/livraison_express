/// Portion d'un texte qui correspond à la recherche.
final class TextMatchModel {
  /// Crée une portion.
  const TextMatchModel({required this.offset, required this.length});

  /// Position du premier caractère.
  final int offset;

  /// Nombre de caractères.
  final int length;
}
