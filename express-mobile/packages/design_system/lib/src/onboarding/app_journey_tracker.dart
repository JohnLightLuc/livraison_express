import 'package:flutter/material.dart';

import '../atoms/app_icons.dart';
import '../context/app_context_x.dart';

/// Suivi d'introduction façon livraison : colis pris, en route, livré.
///
/// Le fil se remplit à mesure qu'on avance et un anneau doré indique l'étape en cours.
class AppJourneyTracker extends StatelessWidget {
  /// Crée le suivi ; [page] est la position fractionnaire du défilement.
  const AppJourneyTracker({required this.count, required this.page, super.key});

  /// Nombre d'étapes.
  final int count;

  /// Position du défilement (1,5 = à mi-chemin entre la 2e et la 3e étape).
  final double page;

  static const double _node = 38;
  static const double _ring = 52;
  static const double _gap = 46;
  static const double _line = 3;

  IconData _icon(int i) {
    if (i == 0) return AppIcons.parcel;
    if (i == count - 1) return AppIcons.house;
    return AppIcons.bike;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const step = _node + _gap;
    final span = (count - 1) * step;
    final progress = page.clamp(0.0, count - 1.0);
    const half = _ring / 2;
    return SizedBox(
      width: _ring,
      height: _ring + span,
      child: Stack(
        children: [
          Positioned(
            left: half - _line / 2,
            top: half,
            width: _line,
            height: span,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.lineStrong,
                borderRadius: BorderRadius.circular(_line),
              ),
            ),
          ),
          Positioned(
            left: half - _line / 2,
            top: half,
            width: _line,
            height: progress * step,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.brand,
                borderRadius: BorderRadius.circular(_line),
              ),
            ),
          ),
          for (var i = 0; i < count; i++)
            Builder(
              builder: (context) {
                final reached = ((page - i) * 2 + 1).clamp(0.0, 1.0);
                return Positioned(
                  left: (_ring - _node) / 2,
                  top: (_ring - _node) / 2 + i * step,
                  width: _node,
                  height: _node,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        tokens.surface200,
                        tokens.brand,
                        reached,
                      ),
                      border: Border.all(
                        color: Color.lerp(
                          tokens.lineStrong,
                          tokens.brand,
                          reached,
                        )!,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      _icon(i),
                      size: 18,
                      color: Color.lerp(
                        tokens.inkMuted,
                        tokens.onBrand,
                        reached,
                      ),
                    ),
                  ),
                );
              },
            ),
          Positioned(
            left: 0,
            top: progress * step,
            width: _ring,
            height: _ring,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: tokens.accent, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
