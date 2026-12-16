import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Illustration « dossier en validation » qui flotte doucement.
class PendingBadge extends StatelessWidget {
  /// Crée l'illustration.
  const PendingBadge({super.key});

  static const double _width = 168;

  @override
  Widget build(BuildContext context) => AppFloating(
    distance: 6,
    child: AppIllustration(
      kind: AppIllustrationKind.pending,
      label: context.l10n.pendingTitle,
      width: _width,
    ),
  );
}
