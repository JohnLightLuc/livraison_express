import 'package:design_system/design_system.dart';

import '../../domain/entities/order/delivery_mode.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellés et illustration d'un [DeliveryMode].
extension DeliveryModeLabelX on DeliveryMode {
  /// Nom du mode.
  String label(AppLocalizations l10n) => switch (this) {
    DeliveryMode.urgent => l10n.modeUrgent,
    DeliveryMode.standard => l10n.modeStandard,
    DeliveryMode.economy => l10n.modeEconomy,
  };

  /// Délai annoncé.
  String eta(AppLocalizations l10n) => switch (this) {
    DeliveryMode.urgent => l10n.modeEtaUrgent,
    DeliveryMode.standard => l10n.modeEtaStandard,
    DeliveryMode.economy => l10n.modeEtaEconomy,
  };

  /// Écart de prix par rapport au standard.
  String priceDelta(AppLocalizations l10n) => switch (this) {
    DeliveryMode.urgent => l10n.modePriceUrgent,
    DeliveryMode.standard => l10n.modePriceStandard,
    DeliveryMode.economy => l10n.modePriceEconomy,
  };

  /// Illustration du design system.
  AppIllustrationKind get illustration => switch (this) {
    DeliveryMode.urgent => AppIllustrationKind.urgent,
    DeliveryMode.standard => AppIllustrationKind.standard,
    DeliveryMode.economy => AppIllustrationKind.economy,
  };
}
