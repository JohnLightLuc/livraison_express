import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Racine du verre liquide : à placer dans `MaterialApp.builder`.
class AppGlassScope extends StatelessWidget {
  /// Enveloppe [child] pour que les surfaces en verre suivent le thème.
  const AppGlassScope({required this.child, super.key});

  /// Application.
  final Widget child;

  /// Précompile les shaders au démarrage (évite un à-coup à la première surface).
  static Future<void> initialize() => LiquidGlassWidgets.initialize();

  @override
  Widget build(BuildContext context) => LiquidGlassWidgets.wrap(
    brightnessResolver: Theme.maybeBrightnessOf,
    child: Material(type: MaterialType.transparency, child: child),
  );
}
