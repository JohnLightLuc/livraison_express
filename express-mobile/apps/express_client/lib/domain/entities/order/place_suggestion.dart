import 'package:equatable/equatable.dart';

/// Lieu proposé pendant la saisie, pas encore localisé (voir `Place`).
final class PlaceSuggestion extends Equatable {
  /// Crée une suggestion.
  const PlaceSuggestion({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  /// Identifiant (à résoudre en lieu localisé).
  final String id;

  /// Nom du lieu.
  final String title;

  /// Précision : commune, quartier.
  final String subtitle;

  @override
  List<Object?> get props => [id, title, subtitle];
}
