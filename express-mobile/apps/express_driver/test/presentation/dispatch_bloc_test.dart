import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/photo_source.dart';
import 'package:express_driver/domain/entities/job/delivery_proof.dart';
import 'package:express_driver/domain/entities/job/geo_point.dart';
import 'package:express_driver/domain/entities/job/job_progress.dart';
import 'package:express_driver/domain/entities/job/job_request.dart';
import 'package:express_driver/domain/entities/job/job_settlement.dart';
import 'package:express_driver/domain/entities/job/job_stage.dart';
import 'package:express_driver/domain/usecases/auth/pick_document_photo_use_case.dart';
import 'package:express_driver/domain/usecases/auth/pick_photo_params.dart';
import 'package:express_driver/domain/usecases/job/accept_job_params.dart';
import 'package:express_driver/domain/usecases/job/accept_job_use_case.dart';
import 'package:express_driver/domain/usecases/job/advance_job_params.dart';
import 'package:express_driver/domain/usecases/job/advance_job_use_case.dart';
import 'package:express_driver/domain/usecases/job/go_online_use_case.dart';
import 'package:express_driver/domain/usecases/job/watch_job_requests_use_case.dart';
import 'package:express_driver/presentation/dispatch/bloc/dispatch_bloc.dart';
import 'package:express_driver/presentation/dispatch/bloc/dispatch_event.dart';
import 'package:express_driver/presentation/dispatch/bloc/dispatch_state.dart';
import 'package:express_driver/presentation/dispatch/bloc/dispatch_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGoOnline extends Mock implements GoOnlineUseCase {}

class MockWatch extends Mock implements WatchJobRequestsUseCase {}

class MockAccept extends Mock implements AcceptJobUseCase {}

class MockAdvance extends Mock implements AdvanceJobUseCase {}

class MockPick extends Mock implements PickDocumentPhotoUseCase {}

const request = JobRequest(
  id: 'job-1',
  pickupName: 'Angré',
  dropoffName: 'Plateau',
  pickup: GeoPoint(5.4, -4.0),
  dropoff: GeoPoint(5.3, -4.0),
  distanceKm: 12.4,
  durationMinutes: 34,
  clientPrice: 2000,
  needsInsulatedBag: false,
  expiresInSeconds: 20,
);
const wait = Duration(milliseconds: 30);

void main() {
  late MockGoOnline goOnline;
  late MockWatch watch;
  late MockAccept accept;
  late MockAdvance advance;
  late MockPick pick;
  late StreamController<Result<JobRequest>> requests;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const AcceptJobParams(requestId: '', price: 0));
    registerFallbackValue(const AdvanceJobParams(jobId: ''));
    registerFallbackValue(const PickPhotoParams(source: PhotoSource.camera));
  });
  setUp(() {
    goOnline = MockGoOnline();
    watch = MockWatch();
    accept = MockAccept();
    advance = MockAdvance();
    pick = MockPick();
    requests = StreamController<Result<JobRequest>>();
    when(() => goOnline(any())).thenAnswer((_) async => const Success(null));
    when(() => watch()).thenAnswer((_) => requests.stream);
  });
  tearDown(() => unawaited(requests.close()));

  DispatchBloc build() => DispatchBloc(goOnline, watch, accept, advance, pick);

  Future<void> receive(DispatchBloc b) async {
    b.add(const DispatchOnlineToggled(true));
    await Future<void>.delayed(wait);
    requests.add(const Success(request));
    await Future<void>.delayed(wait);
  }

  blocTest<DispatchBloc, DispatchState>(
    'crédit insuffisant : échec puis retour hors ligne',
    build: () {
      when(
        () => goOnline(any()),
      ).thenAnswer((_) async => const ErrorResult(InsufficientCreditFailure()));
      return build();
    },
    act: (b) => b.add(const DispatchOnlineToggled(true)),
    wait: wait,
    expect: () => [
      const DispatchState(
        status: DispatchStatus.failure,
        failure: InsufficientCreditFailure(),
      ),
      const DispatchState(),
    ],
  );

  blocTest<DispatchBloc, DispatchState>(
    'en ligne : une demande reçue est proposée au prix du client',
    build: build,
    act: receive,
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.offered);
      expect(b.state.request, request);
      expect(b.state.counterPrice, 2000);
      expect(b.state.isCounterOffer, isFalse);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'la contre-offre reste entre 100 % et 150 % du prix du client',
    build: build,
    act: (b) async {
      await receive(b);
      for (var i = 0; i < 40; i++) {
        b.add(const DispatchCounterStepped(1));
      }
      await Future<void>.delayed(wait);
      expect(b.state.counterPrice, 3000);
      for (var i = 0; i < 80; i++) {
        b.add(const DispatchCounterStepped(-1));
      }
    },
    wait: wait,
    verify: (b) => expect(b.state.counterPrice, 2000),
  );

  blocTest<DispatchBloc, DispatchState>(
    'ignorer la demande : retour en attente',
    build: build,
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestDeclined());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.waiting);
      expect(b.state.request, isNull);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'accepter avec contre-offre, livrer, puis fermer le décompte',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      var calls = 0;
      when(() => advance(any())).thenAnswer((_) async {
        calls++;
        return Success(
          calls == 1
              ? const JobProgress(stage: JobStage.toDropoff)
              : const JobProgress(
                  stage: JobStage.delivered,
                  settlement: JobSettlement(
                    cashCollected: 2100,
                    commission: 200,
                  ),
                ),
        );
      });
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchCounterStepped(2));
      await Future<void>.delayed(wait);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      expect(b.state.status, DispatchStatus.ongoing);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      expect(b.state.stage, JobStage.toDropoff);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      expect(b.state.status, DispatchStatus.delivered);
      expect(b.state.settlement?.netEarnings, 1900);
      b.add(const DispatchJobFinished());
    },
    wait: wait,
    verify: (b) {
      verify(
        () => accept(const AcceptJobParams(requestId: 'job-1', price: 2100)),
      ).called(1);
      expect(b.state.status, DispatchStatus.waiting);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'passer hors ligne annule l’écoute des demandes',
    build: build,
    act: (b) async {
      b.add(const DispatchOnlineToggled(true));
      await Future<void>.delayed(wait);
      b.add(const DispatchOnlineToggled(false));
    },
    wait: wait,
    verify: (b) => expect(b.state.status, DispatchStatus.offline),
  );

  blocTest<DispatchBloc, DispatchState>(
    'une demande refusée n\'est plus proposée quand le serveur la renvoie',
    build: build,
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestDeclined());
      await Future<void>.delayed(wait);
      requests.add(const Success(request));
      await Future<void>.delayed(wait);
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.waiting);
      expect(b.state.request, isNull);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'livraison : le code saisi et la photo prise partent avec la preuve',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(() => advance(any())).thenAnswer(
        (_) async => const Success(JobProgress(stage: JobStage.toDropoff)),
      );
      when(
        () => pick(any()),
      ).thenAnswer((_) async => const Success('/tmp/p.jpg'));
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      b.add(const DispatchProofPhotoRequested());
      await Future<void>.delayed(wait);
      b.add(const DispatchJobAdvanced(code: '1234'));
      await Future<void>.delayed(wait);
    },
    wait: wait,
    verify: (b) {
      expect(b.state.proofPhotoPath, '/tmp/p.jpg');
      verify(
        () => advance(
          const AdvanceJobParams(
            jobId: 'job-1',
            proof: DeliveryProof(code: '1234', photoPath: '/tmp/p.jpg'),
          ),
        ),
      ).called(1);
    },
  );
}
