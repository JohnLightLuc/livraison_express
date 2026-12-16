import 'package:equatable/equatable.dart';

import 'place_kind.dart';
import 'text_match.dart';

/// Lieu proposé pendant la saisie, pas encore localisé (voir `Place`).
final class PlaceSuggestion extends Equatable {
  /// Crée une suggestion.
  const PlaceSuggestion({
    required this.id,
    required this.title,
    required this.subtitle,
    this.distanceMeters,
    this.matches = const [],
    this.kind = PlaceKind.place,
  });

  /// Identifiant (à résoudre en lieu localisé).
  final String id;

  /// Nom du lieu.
  final String title;

  /// Précision : commune, quartier.
  final String subtitle;

  /// Distance à vol d'oiseau depuis la position de référence, en mètres.
  final int? distanceMeters;

  /// Portions du [title] qui correspondent à la recherche.
  final List<TextMatch> matches;

  /// Catégorie du lieu.
  final PlaceKind kind;

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    distanceMeters,
    matches,
    kind,
  ];
}
