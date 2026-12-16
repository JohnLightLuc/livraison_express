import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/text_match.dart';

/// Titre d'un lieu avec les portions qui correspondent à la recherche mises en valeur.
class HighlightedTitle extends StatelessWidget {
  /// Crée le titre.
  const HighlightedTitle({
    required this.title,
    required this.matches,
    super.key,
  });

  /// Texte complet.
  final String title;

  /// Portions à mettre en valeur.
  final List<TextMatch> matches;

  @override
  Widget build(BuildContext context) {
    final base = context.text.label;
    final strong = base.copyWith(color: context.tokens.brand);
    final spans = <TextSpan>[];
    var cursor = 0;
    final ordered = [...matches]..sort((a, b) => a.offset.compareTo(b.offset));
    for (final m in ordered) {
      final start = m.offset.clamp(cursor, title.length);
      final end = (m.offset + m.length).clamp(start, title.length);
      if (start > cursor) {
        spans.add(TextSpan(text: title.substring(cursor, start)));
      }
      if (end > start) {
        spans.add(TextSpan(text: title.substring(start, end), style: strong));
      }
      cursor = end;
    }
    if (cursor < title.length) {
      spans.add(TextSpan(text: title.substring(cursor)));
    }
    return Text.rich(TextSpan(style: base, children: spans));
  }
}
