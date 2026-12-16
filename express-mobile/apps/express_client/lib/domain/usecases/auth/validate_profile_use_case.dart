import 'package:injectable/injectable.dart';

import '../../entities/auth/profile_form_error.dart';

/// Valide localement le prénom et le nom avant tout appel réseau.
@injectable
class ValidateProfileUseCase {
  /// Crée le cas d'usage.
  const ValidateProfileUseCase();

  /// Longueur minimale d'un nom ou prénom.
  static const int minLength = 2;

  /// Erreurs de saisie ; ensemble vide si tout est valide.
  Set<ProfileFormError> call({
    required String firstName,
    required String lastName,
  }) => {
    if (firstName.trim().length < minLength) ProfileFormError.firstNameTooShort,
    if (lastName.trim().length < minLength) ProfileFormError.lastNameTooShort,
  };
}
