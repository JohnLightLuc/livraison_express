import 'package:equatable/equatable.dart';

/// Portion d'un texte qui correspond à la recherche (à mettre en valeur).
final class TextMatch extends Equatable {
  /// Crée une portion : [length] caractères à partir de [offset].
  const TextMatch({required this.offset, required this.length});

  /// Position du premier caractère.
  final int offset;

  /// Nombre de caractères.
  final int length;

  @override
  List<Object?> get props => [offset, length];
}
