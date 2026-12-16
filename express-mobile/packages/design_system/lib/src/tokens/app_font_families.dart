/// Familles de polices embarquées (préfixe `packages/design_system/` : elles
/// vivent dans ce package, pas dans l'app qui les utilise).
abstract final class AppFontFamilies {
  /// Titres et prix : Fraunces, serif doux à l'esprit éditorial.
  static const String display = 'packages/design_system/Fraunces';

  /// Texte courant et interface : Instrument Sans.
  static const String body = 'packages/design_system/InstrumentSans';
}
