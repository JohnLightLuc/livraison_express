import 'package:flutter/material.dart';

import '../motion/app_page_transitions.dart';

/// Builder de transition de route Material : fondu + glissement doux.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Crée le builder.
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AppPageTransitions.build(context, animation, secondaryAnimation, child);
}
