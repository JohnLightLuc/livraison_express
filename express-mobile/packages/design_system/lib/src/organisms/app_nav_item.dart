import 'package:flutter/widgets.dart';

/// Entrée de la barre de navigation.
class AppNavItem {
  /// Crée une entrée ; [label] vient de l'i18n.
  const AppNavItem({required this.icon, required this.label});

  /// Icône.
  final IconData icon;

  /// Libellé.
  final String label;
}
