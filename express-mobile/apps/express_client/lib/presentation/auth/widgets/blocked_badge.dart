import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Illustration « compte bloqué » qui flotte doucement.
class BlockedBadge extends StatelessWidget {
  /// Crée l'illustration.
  const BlockedBadge({super.key});

  static const double _width = 168;

  @override
  Widget build(BuildContext context) => AppFloating(
    distance: 6,
    child: AppIllustration(
      kind: AppIllustrationKind.blocked,
      label: context.l10n.blockedTitle,
      width: _width,
    ),
  );
}
