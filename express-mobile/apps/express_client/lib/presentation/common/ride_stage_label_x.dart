import '../../domain/entities/ride/ride_stage.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellés d'une [RideStage].
extension RideStageLabelX on RideStage {
  /// Phrase décrivant l'étape en cours.
  String headline(AppLocalizations l10n) => switch (this) {
    RideStage.toPickup => l10n.rideStageToPickup,
    RideStage.pickedUp => l10n.rideStagePickedUp,
    RideStage.delivering => l10n.rideStageDelivering,
    RideStage.delivered => l10n.rideStageDelivered,
  };

  /// Libellé court sous la frise.
  String step(AppLocalizations l10n) => switch (this) {
    RideStage.toPickup => l10n.rideStepPickup,
    RideStage.pickedUp => l10n.rideStepPicked,
    RideStage.delivering => l10n.rideStepDelivering,
    RideStage.delivered => l10n.rideStepDelivered,
  };
}
