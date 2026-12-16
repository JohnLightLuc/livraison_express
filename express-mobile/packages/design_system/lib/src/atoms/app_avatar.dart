import 'package:flutter/material.dart';

import '../context/app_context_x.dart';

/// Avatar circulaire à initiales.
class AppAvatar extends StatelessWidget {
  /// Crée un avatar de [size] px.
  const AppAvatar({required this.initials, this.size = 48, super.key});

  /// Initiales affichées (2 caractères au plus).
  final String initials;

  /// Diamètre.
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tokens.brand, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: context.text.title.copyWith(
          color: tokens.onBrand,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
