import 'package:core/core.dart';
import 'package:express_client/domain/entities/support/support_contacts.dart';
import 'package:express_client/domain/repositories/support_repository.dart';
import 'package:express_client/domain/usecases/support/read_support_contacts_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSupportRepository extends Mock implements SupportRepository {}

void main() {
  test('les coordonnées sont lues auprès du repository', () async {
    final repository = MockSupportRepository();
    when(
      repository.readContacts,
    ).thenAnswer((_) async => const Success(SupportContacts(email: 'a@b.ci')));
    expect(
      await ReadSupportContactsUseCase(repository)(const NoParams()),
      const Success(SupportContacts(email: 'a@b.ci')),
    );
    verify(repository.readContacts).called(1);
  });
}
