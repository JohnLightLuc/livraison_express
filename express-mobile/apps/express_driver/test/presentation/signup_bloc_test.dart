import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/application_form_error.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/driver_application.dart';
import 'package:express_driver/domain/entities/auth/driver_zone.dart';
import 'package:express_driver/domain/entities/auth/photo_source.dart';
import 'package:express_driver/domain/entities/auth/vehicle_kind.dart';
import 'package:express_driver/domain/usecases/auth/pick_document_photo_use_case.dart';
import 'package:express_driver/domain/usecases/auth/pick_photo_params.dart';
import 'package:express_driver/domain/usecases/auth/submit_application_use_case.dart';
import 'package:express_driver/domain/usecases/auth/validate_application_use_case.dart';
import 'package:express_driver/presentation/auth/bloc/signup_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/signup_event.dart';
import 'package:express_driver/presentation/auth/bloc/signup_state.dart';
import 'package:express_driver/presentation/auth/bloc/signup_status.dart';
import 'package:express_driver/presentation/auth/bloc/signup_step.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubmit extends Mock implements SubmitApplicationUseCase {}

class MockPick extends Mock implements PickDocumentPhotoUseCase {}

void main() {
  final expiry = DateTime(2030, 5, 9);
  late MockSubmit submit;
  late MockPick pick;

  setUpAll(
    () => registerFallbackValue(
      const DriverApplication(
        firstName: '',
        lastName: '',
        zone: DriverZone.cocody,
        vehicle: VehicleKind.moto,
        documents: {},
      ),
    ),
  );
  setUpAll(
    () => registerFallbackValue(
      const PickPhotoParams(source: PhotoSource.camera),
    ),
  );
  setUp(() {
    submit = MockSubmit();
    pick = MockPick();
    when(() => pick(any())).thenAnswer((i) async {
      final p = i.positionalArguments.first as PickPhotoParams;
      return Success('/tmp/${p.source.name}.jpg');
    });
  });

  SignupBloc build() =>
      SignupBloc(submit, const ValidateApplicationUseCase(), pick);

  Future<void> fillIdentity(SignupBloc b) async {
    b
      ..add(const SignupFirstNameChanged('Awa'))
      ..add(const SignupLastNameChanged('Diabaté'));
    await Future<void>.delayed(Duration.zero);
  }

  blocTest<SignupBloc, SignupState>(
    'noms trop courts : reste sur l\'étape identité avec les erreurs',
    build: build,
    wait: const Duration(milliseconds: 20),
    act: (b) => b
      ..add(const SignupFirstNameChanged('A'))
      ..add(const SignupNextRequested()),
    verify: (b) {
      expect(b.state.step, SignupStep.identity);
      expect(b.state.errors, {
        ApplicationFormError.firstNameTooShort,
        ApplicationFormError.lastNameTooShort,
      });
    },
  );

  blocTest<SignupBloc, SignupState>(
    'identité valide : passe aux documents, retour possible',
    build: build,
    wait: const Duration(milliseconds: 20),
    act: (b) async {
      await fillIdentity(b);
      b.add(const SignupNextRequested());
      await Future<void>.delayed(Duration.zero);
      expect(b.state.step, SignupStep.documents);
      b.add(const SignupBackRequested());
    },
    verify: (b) => expect(b.state.step, SignupStep.identity),
  );

  blocTest<SignupBloc, SignupState>(
    'documents manquants : aucune soumission',
    build: build,
    wait: const Duration(milliseconds: 20),
    act: (b) => b
      ..add(
        const SignupDocumentRequested(
          kind: DocumentKind.identity,
          source: PhotoSource.camera,
        ),
      )
      ..add(const SignupSubmitted()),
    verify: (b) {
      expect(b.state.errors, {ApplicationFormError.documentsMissing});
      verifyNever(() => submit(any()));
    },
  );

  blocTest<SignupBloc, SignupState>(
    'ajouter une photo, puis la retirer',
    build: build,
    wait: const Duration(milliseconds: 20),
    act: (b) async {
      b.add(
        const SignupDocumentRequested(
          kind: DocumentKind.license,
          source: PhotoSource.gallery,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(b.state.documents, {DocumentKind.license: '/tmp/gallery.jpg'});
      b.add(const SignupDocumentRemoved(DocumentKind.license));
    },
    verify: (b) => expect(b.state.documents, isEmpty),
  );

  blocTest<SignupBloc, SignupState>(
    'dossier complet : envoie zone, véhicule et documents',
    build: () {
      when(() => submit(any())).thenAnswer(
        (_) async => const Success(
          Account(
            id: 'a',
            phone: '0708091011',
            status: AccountStatus.pending,
            firstName: 'Awa',
            lastName: 'Diabaté',
          ),
        ),
      );
      return build();
    },
    wait: const Duration(milliseconds: 20),
    act: (b) async {
      await fillIdentity(b);
      b
        ..add(const SignupZoneSelected(DriverZone.abobo))
        ..add(const SignupVehicleSelected(VehicleKind.moto));
      for (final d in DocumentKind.values) {
        b.add(SignupDocumentRequested(kind: d, source: PhotoSource.camera));
      }
      await Future<void>.delayed(Duration.zero);
      b
        ..add(SignupDocumentExpirySet(kind: DocumentKind.license, date: expiry))
        ..add(
          SignupDocumentExpirySet(kind: DocumentKind.insurance, date: expiry),
        );
      await Future<void>.delayed(Duration.zero);
      b.add(const SignupSubmitted());
    },
    verify: (b) {
      expect(b.state.status, SignupStatus.saved);
      verify(
        () => submit(
          DriverApplication(
            firstName: 'Awa',
            lastName: 'Diabaté',
            zone: DriverZone.abobo,
            vehicle: VehicleKind.moto,
            documents: {
              for (final d in DocumentKind.values) d: '/tmp/camera.jpg',
            },
            expiries: {
              DocumentKind.license: expiry,
              DocumentKind.insurance: expiry,
            },
          ),
        ),
      ).called(1);
    },
  );

  blocTest<SignupBloc, SignupState>(
    'échec réseau : status failure et Failure exposée',
    build: () {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    wait: const Duration(milliseconds: 20),
    act: (b) async {
      for (final d in DocumentKind.values) {
        b.add(SignupDocumentRequested(kind: d, source: PhotoSource.camera));
      }
      await Future<void>.delayed(Duration.zero);
      b
        ..add(SignupDocumentExpirySet(kind: DocumentKind.license, date: expiry))
        ..add(
          SignupDocumentExpirySet(kind: DocumentKind.insurance, date: expiry),
        );
      await Future<void>.delayed(Duration.zero);
      b.add(const SignupSubmitted());
    },
    verify: (b) {
      expect(b.state.status, SignupStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );

  blocTest<SignupBloc, SignupState>(
    'documents sans dates d\'expiration : refusé, rien n\'est envoyé',
    build: build,
    wait: const Duration(milliseconds: 20),
    act: (b) async {
      for (final d in DocumentKind.values) {
        b.add(SignupDocumentRequested(kind: d, source: PhotoSource.camera));
      }
      await Future<void>.delayed(Duration.zero);
      b.add(const SignupSubmitted());
    },
    verify: (b) {
      expect(b.state.errors, {ApplicationFormError.expiryMissing});
      verifyNever(() => submit(any()));
    },
  );
}
