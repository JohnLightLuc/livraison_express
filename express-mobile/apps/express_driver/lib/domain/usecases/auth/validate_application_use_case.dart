import 'package:injectable/injectable.dart';

import '../../entities/auth/application_form_error.dart';
import '../../entities/auth/document_kind.dart';

/// Valide localement le dossier avant tout appel réseau.
@injectable
class ValidateApplicationUseCase {
  /// Crée le cas d'usage.
  const ValidateApplicationUseCase();

  /// Longueur minimale d'un nom ou prénom.
  static const int minNameLength = 2;

  /// Erreurs de l'étape « informations » ; ensemble vide si tout est valide.
  Set<ApplicationFormError> identity({
    required String firstName,
    required String lastName,
  }) => {
    if (firstName.trim().length < minNameLength)
      ApplicationFormError.firstNameTooShort,
    if (lastName.trim().length < minNameLength)
      ApplicationFormError.lastNameTooShort,
  };

  /// Erreurs de l'étape « documents » : tous les documents sont exigés.
  Set<ApplicationFormError> documents(Set<DocumentKind> provided) =>
      provided.containsAll(DocumentKind.values)
      ? const {}
      : const {ApplicationFormError.documentsMissing};

  /// Erreur de date : chaque document qui expire doit avoir sa date.
  Set<ApplicationFormError> expiries({
    required Set<DocumentKind> documents,
    required Set<DocumentKind> expiries,
  }) => documents.where((d) => d.requiresExpiry).every(expiries.contains)
      ? const {}
      : const {ApplicationFormError.expiryMissing};
}
