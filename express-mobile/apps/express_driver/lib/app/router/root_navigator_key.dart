import 'package:flutter/material.dart';

/// Navigateur racine : les écrans plein écran s'ouvrent au-dessus de la coque.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
