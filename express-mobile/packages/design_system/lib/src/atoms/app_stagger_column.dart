import 'package:flutter/widgets.dart';

import '../tokens/app_durations.dart';
import 'app_fade_slide_in.dart';

/// Colonne dont les enfants entrent en cascade.
class AppStaggerColumn extends StatelessWidget {
  /// Crée une colonne en cascade ; [startDelay] retarde le premier élément.
  const AppStaggerColumn({
    required this.children,
    this.startDelay = Duration.zero,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    super.key,
  });

  /// Enfants, entrés dans l'ordre.
  final List<Widget> children;

  /// Attente avant le premier enfant.
  final Duration startDelay;

  /// Alignement transversal.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: crossAxisAlignment,
    children: [
      for (var i = 0; i < children.length; i++)
        AppFadeSlideIn(
          delay: startDelay + AppDurations.stagger * i,
          child: children[i],
        ),
    ],
  );
}
