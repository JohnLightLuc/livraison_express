import 'package:flutter/widgets.dart';

import 'glyph_shape.dart';

/// Une page d'introduction : pictogramme, titre, texte et teinte de fond.
class AppOnboardingSlide {
  /// Crée une page ; [glyph] est la forme que le pictogramme prend sur cette page.
  const AppOnboardingSlide({
    required this.title,
    required this.body,
    required this.tint,
    required this.glyph,
  });

  /// Titre.
  final String title;

  /// Texte d'explication.
  final String body;

  /// Teinte du fond quand la page est affichée.
  final Color tint;

  /// Forme du pictogramme sur cette page.
  final GlyphShape glyph;
}
