import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';

/// Repères de pagination qui s'étirent en continu pendant le glissement.
class AppPageDots extends StatelessWidget {
  /// Crée les repères ; [page] est la position fractionnaire du défilement.
  const AppPageDots({
    required this.count,
    required this.page,
    this.axis = Axis.horizontal,
    super.key,
  });

  /// Nombre de pages.
  final int count;

  /// Page courante, fractionnaire (1,5 = à mi-chemin entre la 2e et la 3e).
  final double page;

  /// Sens de l'alignement des repères (vertical pour une introduction verticale).
  final Axis axis;

  static const double _dot = 8;
  static const double _stretch = 22;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final vertical = axis == Axis.vertical;
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0)
            SizedBox(width: vertical ? 0 : _gap, height: vertical ? _gap : 0),
          Builder(
            builder: (context) {
              final near = (1 - (page - i).abs()).clamp(0.0, 1.0);
              final length = _dot + _stretch * near;
              return Container(
                width: vertical ? _dot : length,
                height: vertical ? length : _dot,
                decoration: BoxDecoration(
                  borderRadius: AppRadii.pill,
                  color: Color.lerp(tokens.lineStrong, tokens.brand, near),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
