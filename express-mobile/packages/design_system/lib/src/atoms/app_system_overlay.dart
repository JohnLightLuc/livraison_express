import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Style de la barre d'état : icônes claires sur fond sombre ([onDark]), sombres sinon.
class AppSystemOverlay extends StatelessWidget {
  /// Crée la zone ; [onDark] vrai quand l'écran a un fond sombre.
  const AppSystemOverlay({
    required this.onDark,
    required this.child,
    super.key,
  });

  /// Fond sombre sous la barre d'état.
  final bool onDark;

  /// Contenu.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: onDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    child: child,
  );
}
