import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';

/// Squelette d'écran : fond du thème, zone de contenu avec gouttière et pied fixe.
class AppScreen extends StatelessWidget {
  /// Crée un écran ; [footer] reste collé en bas (bouton, clavier).
  const AppScreen({required this.body, this.footer, this.leading, super.key});

  /// Contenu principal, défilant si nécessaire.
  final Widget body;

  /// Pied fixe sous le contenu.
  final Widget? footer;

  /// Élément en haut à gauche (bouton retour).
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tokens.surface100,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.s3),
            SizedBox(
              height: AppSpacing.s8,
              child: Align(alignment: Alignment.centerLeft, child: leading),
            ),
            Expanded(child: body),
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.s3),
              footer!,
              const SizedBox(height: AppSpacing.s4),
            ],
          ],
        ),
      ),
    ),
  );
}
