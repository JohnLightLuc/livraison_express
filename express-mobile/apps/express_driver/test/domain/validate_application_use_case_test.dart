import 'package:express_driver/domain/entities/auth/application_form_error.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/usecases/auth/validate_application_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const useCase = ValidateApplicationUseCase();

  test('identité : accepte deux noms de 2 lettres ou plus', () {
    expect(useCase.identity(firstName: 'Awa', lastName: 'Di'), isEmpty);
  });

  test('identité : refuse les noms trop courts, espaces ignorés', () {
    expect(useCase.identity(firstName: ' A ', lastName: ''), {
      ApplicationFormError.firstNameTooShort,
      ApplicationFormError.lastNameTooShort,
    });
  });

  test('documents : tous sont exigés', () {
    expect(useCase.documents(DocumentKind.values.toSet()), isEmpty);
    expect(useCase.documents({DocumentKind.identity}), {
      ApplicationFormError.documentsMissing,
    });
  });

  test('dates d\'expiration : permis et assurance les exigent', () {
    final all = DocumentKind.values.toSet();
    expect(useCase.expiries(documents: all, expiries: {DocumentKind.license}), {
      ApplicationFormError.expiryMissing,
    });
    expect(
      useCase.expiries(
        documents: all,
        expiries: {DocumentKind.license, DocumentKind.insurance},
      ),
      isEmpty,
    );
    expect(
      useCase.expiries(documents: {DocumentKind.identity}, expiries: {}),
      isEmpty,
    );
  });
}
