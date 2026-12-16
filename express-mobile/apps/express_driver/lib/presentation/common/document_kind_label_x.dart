import '../../domain/entities/auth/document_kind.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé localisé d'un [DocumentKind].
extension DocumentKindLabelX on DocumentKind {
  /// Nom du document dans la langue de l'app.
  String label(AppLocalizations l10n) => switch (this) {
    DocumentKind.identity => l10n.documentIdentity,
    DocumentKind.license => l10n.documentLicense,
    DocumentKind.registration => l10n.documentRegistration,
    DocumentKind.insurance => l10n.documentInsurance,
    DocumentKind.photo => l10n.documentPhoto,
  };
}
