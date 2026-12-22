import 'package:core/core.dart';

import '../../l10n/generated/app_localizations.dart';

/// Message localisé d'un [Failure] : l'UI n'affiche jamais le détail technique.
extension FailureMessageX on Failure {
  /// Texte destiné à l'utilisateur.
  String localized(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.failureNetwork,
    TimeoutFailure() => l10n.failureTimeout,
    ServerFailure() => l10n.failureServer,
    RateLimitedFailure() => l10n.failureRateLimited,
    InvalidCodeFailure() => l10n.failureInvalidCode,
    UnauthorizedFailure() => l10n.failureUnauthorized,
    ForbiddenFailure() => l10n.failurePermission,
    InsufficientCreditFailure() => l10n.failureInsufficientCredit,
    NotFoundFailure() => l10n.failureNotFound,
    OfferNotChosenFailure() => l10n.failureOfferNotChosen,
    TooFarFailure(:final distanceMeters, :final maximumMeters) =>
      l10n.failureTooFar(distanceMeters, maximumMeters),
    ActiveOrderLimitFailure() => l10n.failureActiveOrderLimit,
    RideClosedFailure() => l10n.failureRideClosed,
    ValidationFailure() || UnknownFailure() => l10n.failureUnknown,
  };
}
