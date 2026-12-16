import 'package:flutter/painting.dart';

/// Rayons de coins.
abstract final class AppRadii {
  /// 6 px : petites étiquettes.
  static const BorderRadius sm = BorderRadius.all(Radius.circular(6));

  /// 12 px : champs, petites cartes.
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));

  /// 16 px : cartes de choix.
  static const BorderRadius lg = BorderRadius.all(Radius.circular(16));

  /// 20 px : boutons.
  static const BorderRadius xl = BorderRadius.all(Radius.circular(20));

  /// 30 px : feuilles du bas.
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(30),
  );

  /// Pastille complète.
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
