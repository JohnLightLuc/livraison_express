import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/document_replacement.dart';
import 'package:express_driver/domain/entities/auth/photo_source.dart';
import 'package:express_driver/domain/usecases/auth/pick_document_photo_use_case.dart';
import 'package:express_driver/domain/usecases/auth/pick_photo_params.dart';
import 'package:express_driver/domain/usecases/auth/replace_document_use_case.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_event.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_state.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReplace extends Mock implements ReplaceDocumentUseCase {}

class MockPick extends Mock implements PickDocumentPhotoUseCase {}

void main() {
  const license = DocumentKind.license;
  final expiry = DateTime(2030, 5, 9);
  final ready = ReplaceDocumentState(
    photos: const {license: '/tmp/a.jpg'},
    expiries: {license: expiry},
  );
  late MockReplace replace;
  late MockPick pick;

  setUpAll(() {
    registerFallbackValue(
      const DocumentReplacement(kind: license, photoPath: ''),
    );
    registerFallbackValue(const PickPhotoParams(source: PhotoSource.camera));
  });
  setUp(() {
    replace = MockReplace();
    pick = MockPick();
  });

  ReplaceDocumentBloc build() => ReplaceDocumentBloc(replace, pick);

  test('envoi possible seulement avec la photo et la date exigée', () {
    const photoOnly = ReplaceDocumentState(
      photos: {license: '/tmp/a.jpg', DocumentKind.identity: '/tmp/b.jpg'},
    );
    expect(photoOnly.canSend(license), isFalse);
    expect(photoOnly.canSend(DocumentKind.identity), isTrue);
    expect(photoOnly.canSend(DocumentKind.photo), isFalse);
    expect(ready.canSend(license), isTrue);
  });

  blocTest<ReplaceDocumentBloc, ReplaceDocumentState>(
    'nouvelle photo : l\'échec précédent est effacé, la photo est ajoutée',
    build: () {
      when(() => pick(any())).thenAnswer((_) async => const Success('/tmp/a'));
      return build();
    },
    seed: () => const ReplaceDocumentState(
      status: ReplaceDocumentStatus.failure,
      failure: NetworkFailure(),
    ),
    act: (b) => b.add(
      const ReplaceDocumentPhotoRequested(
        kind: license,
        source: PhotoSource.gallery,
      ),
    ),
    expect: () => [
      const ReplaceDocumentState(),
      const ReplaceDocumentState(photos: {license: '/tmp/a'}),
    ],
  );

  blocTest<ReplaceDocumentBloc, ReplaceDocumentState>(
    'document incomplet : rien n\'est envoyé',
    build: build,
    act: (b) => b.add(const ReplaceDocumentSubmitted(license)),
    expect: () => <ReplaceDocumentState>[],
    verify: (_) => verifyNever(() => replace(any())),
  );

  blocTest<ReplaceDocumentBloc, ReplaceDocumentState>(
    'envoi réussi : la saisie du document est effacée',
    build: () {
      when(() => replace(any())).thenAnswer(
        (_) async => const Success(
          Account(id: '1', phone: '', status: AccountStatus.pending),
        ),
      );
      return build();
    },
    seed: () => ready,
    act: (b) => b.add(const ReplaceDocumentSubmitted(license)),
    expect: () => [
      ready.copyWith(status: ReplaceDocumentStatus.sending, sending: license),
      const ReplaceDocumentState(status: ReplaceDocumentStatus.sent),
    ],
    verify: (_) => verify(
      () => replace(
        DocumentReplacement(
          kind: license,
          photoPath: '/tmp/a.jpg',
          expiry: expiry,
        ),
      ),
    ).called(1),
  );

  blocTest<ReplaceDocumentBloc, ReplaceDocumentState>(
    'envoi impossible : la photo est gardée pour réessayer',
    build: () {
      when(
        () => replace(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    seed: () => ready,
    act: (b) => b.add(const ReplaceDocumentSubmitted(license)),
    expect: () => [
      ready.copyWith(status: ReplaceDocumentStatus.sending, sending: license),
      ready.copyWith(
        status: ReplaceDocumentStatus.failure,
        failure: const NetworkFailure(),
      ),
    ],
  );
}
