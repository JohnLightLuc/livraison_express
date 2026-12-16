import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

import 'app_font_families.dart';
import 'app_font_sizes.dart';
import 'app_tokens.dart';

/// Styles de texte dérivés des jetons.
@immutable
class AppTextStyles {
  /// Construit les styles pour un jeu de [tokens].
  AppTextStyles(AppTokens tokens)
    : hero = TextStyle(
        fontFamily: AppFontFamilies.display,
        fontSize: AppFontSizes.hero,
        height: 1.02,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        color: tokens.ink,
      ),
      display = TextStyle(
        fontFamily: AppFontFamilies.display,
        fontSize: AppFontSizes.display,
        height: 1.05,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: tokens.ink,
      ),
      heading = TextStyle(
        fontFamily: AppFontFamilies.display,
        fontSize: AppFontSizes.heading,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: tokens.ink,
      ),
      title = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.title,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
      ),
      body = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.body,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: tokens.ink,
      ),
      bodyMuted = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.body,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: tokens.inkMuted,
      ),
      bodySm = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.bodySm,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: tokens.inkMuted,
      ),
      label = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.bodySm,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
      ),
      caption = TextStyle(
        fontFamily: AppFontFamilies.body,
        fontSize: AppFontSizes.caption,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: tokens.inkMuted,
      ),
      price = TextStyle(
        fontFamily: AppFontFamilies.display,
        fontSize: AppFontSizes.price,
        height: 1.05,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: tokens.priceInk,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Accroche d'écran d'accueil.
  final TextStyle hero;

  /// Titre d'écran.
  final TextStyle display;

  /// Titre de section.
  final TextStyle heading;

  /// Titre de carte.
  final TextStyle title;

  /// Texte courant.
  final TextStyle body;

  /// Texte courant atténué.
  final TextStyle bodyMuted;

  /// Texte secondaire.
  final TextStyle bodySm;

  /// Libellé de contrôle.
  final TextStyle label;

  /// Légende en capitales.
  final TextStyle caption;

  /// Prix mis en avant.
  final TextStyle price;
}
