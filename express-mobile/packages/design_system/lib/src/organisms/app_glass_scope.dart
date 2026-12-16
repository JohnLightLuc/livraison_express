import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final icons = dark ? Brightness.light : Brightness.dark;
    // Barres système transparentes, icônes lisibles dans les deux thèmes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        statusBarIconBrightness: icons,
        systemNavigationBarIconBrightness: icons,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
