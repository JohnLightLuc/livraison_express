import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_radii.dart';

/// Groupe de lignes de menu dans une carte, séparées par un filet.
class AppMenuGroup extends StatelessWidget {
  /// Crée le groupe.
  const AppMenuGroup({required this.children, super.key});

  /// Lignes du groupe (en général des `AppMenuTile`).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface200,
        borderRadius: AppRadii.lg,
        border: Border.all(color: tokens.line),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.lg,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: tokens.line),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
