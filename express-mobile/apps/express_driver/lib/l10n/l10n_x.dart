import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// Accès rapide aux textes localisés : `context.l10n`.
extension L10nX on BuildContext {
  /// Textes de l'application dans la langue courante.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
