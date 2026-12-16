import 'package:flutter/material.dart';

import '../tokens/app_text_styles.dart';
import '../tokens/app_tokens.dart';

/// Accès rapide aux jetons et styles depuis un [BuildContext].
extension AppContextX on BuildContext {
  /// Jetons de couleur du thème courant.
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;

  /// Styles de texte du thème courant.
  AppTextStyles get text => AppTextStyles(tokens);
}
