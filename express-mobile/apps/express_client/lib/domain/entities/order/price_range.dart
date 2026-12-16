import 'package:equatable/equatable.dart';

import 'acceptance_chance.dart';

/// Prix recommandé et fourchette proposable, en FCFA.
final class PriceRange extends Equatable {
  /// Crée une fourchette.
  const PriceRange({
    required this.recommended,
    required this.min,
    required this.max,
  });

  /// Prix recommandé.
  final int recommended;

  /// Prix minimum proposable.
  final int min;

  /// Prix maximum proposable.
  final int max;

  /// Vrai si [price] est dans la fourchette.
  bool contains(int price) => price >= min && price <= max;

  /// Chances d'acceptation d'une offre à [price] : sous 90 % du recommandé
  /// elles sont faibles, au-dessus de 110 % elles sont très bonnes.
  AcceptanceChance chanceOf(int price) {
    final ratio = price / recommended;
    if (ratio < 0.9) return AcceptanceChance.low;
    if (ratio > 1.1) return AcceptanceChance.high;
    return AcceptanceChance.good;
  }

  @override
  List<Object?> get props => [recommended, min, max];
}
