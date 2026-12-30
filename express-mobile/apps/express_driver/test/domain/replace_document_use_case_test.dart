import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/document_replacement.dart';
import 'package:express_driver/domain/repositories/auth_repository.dart';
import 'package:express_driver/domain/usecases/auth/replace_document_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  test('transmet le document au repository', () async {
    const replacement = DocumentReplacement(
      kind: DocumentKind.identity,
      photoPath: '/tmp/a.jpg',
    );
    const result = Success(
      Account(id: '1', phone: '', status: AccountStatus.pending),
    );
    final repository = MockAuthRepository();
    when(
      () => repository.replaceDocument(replacement),
    ).thenAnswer((_) async => result);
    expect(await ReplaceDocumentUseCase(repository)(replacement), result);
  });
}
