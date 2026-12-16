import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Jetons de couleur sémantiques, portés par le thème (clair ou sombre).
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  /// Crée un jeu de jetons.
  const AppTokens({
    required this.surface100,
    required this.surface200,
    required this.surface300,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.onBrand,
    required this.brandTint,
    required this.accent,
    required this.onAccent,
    required this.accentTint,
    required this.accentInk,
    required this.danger,
    required this.dangerTint,
    required this.info,
    required this.infoTint,
    required this.focus,
    required this.priceInk,
    required this.glass,
    required this.glassHighlight,
    required this.glassLine,
    required this.scrim,
    required this.hero,
    required this.heroLattice,
    required this.onHero,
    required this.onHeroMuted,
  });

  /// Thème clair.
  static const AppTokens light = AppTokens(
    surface100: AppPalette.ivory,
    surface200: AppPalette.white,
    surface300: AppPalette.sand,
    line: AppPalette.sandLine,
    lineStrong: AppPalette.stone,
    ink: AppPalette.forestInk,
    inkMuted: AppPalette.forestMuted,
    brand: AppPalette.emerald,
    onBrand: AppPalette.ivory,
    brandTint: AppPalette.emeraldTint,
    accent: AppPalette.gold,
    onAccent: AppPalette.goldOn,
    accentTint: AppPalette.goldTint,
    accentInk: AppPalette.goldInk,
    danger: AppPalette.brick,
    dangerTint: AppPalette.brickTint,
    info: AppPalette.sage,
    infoTint: AppPalette.sageTint,
    focus: AppPalette.emerald,
    priceInk: AppPalette.goldInk,
    glass: Color(0x9EFFFFFF),
    glassHighlight: Color(0xE6FFFFFF),
    glassLine: Color(0x8CFFFFFF),
    scrim: AppPalette.scrim,
    hero: AppPalette.hero,
    heroLattice: AppPalette.heroLattice,
    onHero: AppPalette.ivory,
    onHeroMuted: Color(0xB8F7F5F0),
  );

  /// Thème sombre.
  static const AppTokens dark = AppTokens(
    surface100: AppPalette.night,
    surface200: AppPalette.nightRaised,
    surface300: AppPalette.nightSunken,
    line: AppPalette.nightLine,
    lineStrong: AppPalette.nightStone,
    ink: AppPalette.nightInk,
    inkMuted: AppPalette.nightMuted,
    brand: AppPalette.mint,
    onBrand: AppPalette.mintOn,
    brandTint: AppPalette.mintTint,
    accent: AppPalette.amber,
    onAccent: AppPalette.goldOn,
    accentTint: AppPalette.amberTint,
    accentInk: AppPalette.amberInk,
    danger: AppPalette.coral,
    dangerTint: AppPalette.coralTint,
    info: AppPalette.nightSage,
    infoTint: AppPalette.nightSageTint,
    focus: AppPalette.mint,
    priceInk: AppPalette.amber,
    glass: Color(0x9E121E19),
    glassHighlight: Color(0x24FFFFFF),
    glassLine: Color(0x14FFFFFF),
    scrim: AppPalette.scrim,
    hero: AppPalette.hero,
    heroLattice: AppPalette.heroLattice,
    onHero: AppPalette.ivory,
    onHeroMuted: Color(0xB8F7F5F0),
  );

  /// Fond des écrans.
  final Color surface100;

  /// Cartes, champs, feuilles.
  final Color surface200;

  /// Zones en creux.
  final Color surface300;

  /// Filets décoratifs.
  final Color line;

  /// Bordures de contrôles (contraste 3:1).
  final Color lineStrong;

  /// Texte principal.
  final Color ink;

  /// Texte secondaire.
  final Color inkMuted;

  /// Couleur de marque.
  final Color brand;

  /// Texte sur [brand].
  final Color onBrand;

  /// Fond léger de la marque.
  final Color brandTint;

  /// Or : prix et négociation.
  final Color accent;

  /// Texte sur [accent].
  final Color onAccent;

  /// Fond léger de l'or.
  final Color accentTint;

  /// Texte or lisible sur fond clair.
  final Color accentInk;

  /// Erreurs.
  final Color danger;

  /// Fond des erreurs.
  final Color dangerTint;

  /// Information.
  final Color info;

  /// Fond des informations.
  final Color infoTint;

  /// Anneau de focus.
  final Color focus;

  /// Couleur d'un prix mis en avant.
  final Color priceInk;

  /// Verre dépoli.
  final Color glass;

  /// Reflet haut du verre.
  final Color glassHighlight;

  /// Liseré du verre.
  final Color glassLine;

  /// Voile derrière une feuille.
  final Color scrim;

  /// Fond des écrans d'accueil sombres.
  final Color hero;

  /// Traits du motif doré.
  final Color heroLattice;

  /// Texte principal sur [hero].
  final Color onHero;

  /// Texte secondaire sur [hero].
  final Color onHeroMuted;

  @override
  AppTokens copyWith({Color? brand, Color? accent}) => AppTokens(
    surface100: surface100,
    surface200: surface200,
    surface300: surface300,
    line: line,
    lineStrong: lineStrong,
    ink: ink,
    inkMuted: inkMuted,
    brand: brand ?? this.brand,
    onBrand: onBrand,
    brandTint: brandTint,
    accent: accent ?? this.accent,
    onAccent: onAccent,
    accentTint: accentTint,
    accentInk: accentInk,
    danger: danger,
    dangerTint: dangerTint,
    info: info,
    infoTint: infoTint,
    focus: focus,
    priceInk: priceInk,
    glass: glass,
    glassHighlight: glassHighlight,
    glassLine: glassLine,
    scrim: scrim,
    hero: hero,
    heroLattice: heroLattice,
    onHero: onHero,
    onHeroMuted: onHeroMuted,
  );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppTokens(
      surface100: mix(surface100, other.surface100),
      surface200: mix(surface200, other.surface200),
      surface300: mix(surface300, other.surface300),
      line: mix(line, other.line),
      lineStrong: mix(lineStrong, other.lineStrong),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
      brandTint: mix(brandTint, other.brandTint),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentTint: mix(accentTint, other.accentTint),
      accentInk: mix(accentInk, other.accentInk),
      danger: mix(danger, other.danger),
      dangerTint: mix(dangerTint, other.dangerTint),
      info: mix(info, other.info),
      infoTint: mix(infoTint, other.infoTint),
      focus: mix(focus, other.focus),
      priceInk: mix(priceInk, other.priceInk),
      glass: mix(glass, other.glass),
      glassHighlight: mix(glassHighlight, other.glassHighlight),
      glassLine: mix(glassLine, other.glassLine),
      scrim: mix(scrim, other.scrim),
      hero: mix(hero, other.hero),
      heroLattice: mix(heroLattice, other.heroLattice),
      onHero: mix(onHero, other.onHero),
      onHeroMuted: mix(onHeroMuted, other.onHeroMuted),
    );
  }
}
