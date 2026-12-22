import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_durations.dart';
import 'glyph_morph_painter.dart';
import 'glyph_shape.dart';

/// Pictogramme unique qui se transforme en le suivant au fil du défilement.
class AppMorphGlyph extends HookWidget {
  /// Crée le pictogramme ; [page] est la position fractionnaire du défilement.
  const AppMorphGlyph({required this.shapes, required this.page, super.key});

  /// Une forme par page.
  final List<GlyphShape> shapes;

  /// Position du défilement (1,5 = à mi-chemin entre la 2e et la 3e page).
  final double page;

  static const double _width = 6;

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    final orbit = useAnimationController(duration: AppDurations.sceneLoop);
    useEffect(() {
      if (!reduce) orbit.repeat();
      return null;
    }, [reduce]);
    final tokens = context.tokens;
    final clamped = page.clamp(0.0, shapes.length - 1.0);
    final index = clamped.floor().clamp(0, shapes.length - 2);
    final raw = clamped - index;
    final morph = Curves.easeInOutCubic.transform(raw.clamp(0.0, 1.0));
    final pulse = 1 - 0.1 * (1 - (2 * morph - 1).abs());
    return AnimatedBuilder(
      animation: orbit,
      builder: (context, _) => Transform.scale(
        scale: pulse,
        child: CustomPaint(
          size: Size.infinite,
          painter: GlyphMorphPainter(
            from: shapes[index],
            to: shapes[index + 1],
            morph: morph,
            orbit: orbit.value,
            color: tokens.brand,
            dotColor: tokens.accent,
            width: _width,
          ),
        ),
      ),
    );
  }
}
