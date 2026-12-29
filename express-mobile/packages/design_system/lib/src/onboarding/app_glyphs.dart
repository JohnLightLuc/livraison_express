import 'dart:ui';

import 'glyph_shape.dart';
import 'line_art_shapes.dart';

/// Les pictogrammes de l'introduction ; le E de la marque ouvre le parcours.
abstract final class AppGlyphs {
  static const Rect _box = Rect.fromLTWH(0, 0, 100, 100);

  /// Lettre E de Express.
  static final GlyphShape e = GlyphShape.fromPath(LineArtShapes.letterE(_box));

  /// Épingle de lieu.
  static final GlyphShape pin = GlyphShape.fromPath(
    LineArtShapes.pin(const Offset(50, 100), 100),
  );

  /// Billet de banque.
  static final GlyphShape banknote = GlyphShape.fromPath(
    LineArtShapes.banknote(const Rect.fromLTWH(0, 20, 100, 60)),
  );

  /// Moto de livraison.
  static final GlyphShape moto = GlyphShape.fromPath(
    LineArtShapes.moto(const Rect.fromLTWH(0, 10, 100, 80)),
  );
}
