import 'package:express_client/domain/entities/auth/profile_form_error.dart';
import 'package:express_client/domain/usecases/auth/validate_profile_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const useCase = ValidateProfileUseCase();

  test('accepte deux noms de 2 lettres ou plus', () {
    expect(useCase(firstName: 'Awa', lastName: 'Di'), isEmpty);
  });

  test('refuse les noms trop courts, espaces ignorés', () {
    expect(useCase(firstName: ' A ', lastName: ''), {
      ProfileFormError.firstNameTooShort,
      ProfileFormError.lastNameTooShort,
    });
  });
}
