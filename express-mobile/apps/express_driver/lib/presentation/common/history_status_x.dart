import 'package:design_system/design_system.dart';

import '../../domain/entities/history/history_status.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé et tonalité d'un [HistoryStatus].
extension HistoryStatusX on HistoryStatus {
  /// Libellé localisé.
  String label(AppLocalizations l10n) => switch (this) {
    HistoryStatus.searching => l10n.historyStatusSearching,
    HistoryStatus.ongoing => l10n.historyStatusOngoing,
    HistoryStatus.delivered => l10n.historyStatusDelivered,
    HistoryStatus.cancelled => l10n.historyStatusCancelled,
    HistoryStatus.disputed => l10n.historyStatusDisputed,
  };

  /// Tonalité de la pastille.
  AppStatusTone get tone => switch (this) {
    HistoryStatus.searching => AppStatusTone.info,
    HistoryStatus.ongoing => AppStatusTone.warning,
    HistoryStatus.delivered => AppStatusTone.success,
    HistoryStatus.cancelled => AppStatusTone.neutral,
    HistoryStatus.disputed => AppStatusTone.danger,
  };
}
