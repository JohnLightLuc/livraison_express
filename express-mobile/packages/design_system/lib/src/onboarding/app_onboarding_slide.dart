import 'package:flutter/widgets.dart';

/// Une page d'introduction : scène animée, titre, texte et teinte de fond.
class AppOnboardingSlide {
  /// Crée une page ; [sceneBuilder] reçoit `index - page` pour la parallaxe.
  const AppOnboardingSlide({
    required this.title,
    required this.body,
    required this.tint,
    required this.sceneBuilder,
  });

  /// Titre.
  final String title;

  /// Texte d'explication.
  final String body;

  /// Teinte du fond quand la page est affichée.
  final Color tint;

  /// Construit la scène pour un écart [delta] à la page courante.
  final Widget Function(BuildContext context, double delta) sceneBuilder;
}
