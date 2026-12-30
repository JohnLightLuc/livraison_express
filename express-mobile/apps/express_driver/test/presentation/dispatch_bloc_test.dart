import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/photo_source.dart';
import 'package:express_driver/domain/entities/job/delivery_proof.dart';
import 'package:express_driver/domain/entities/job/driver_availability.dart';
import 'package:express_driver/domain/entities/job/geo_point.dart';
import 'package:express_driver/domain/entities/job/job_progress.dart';
import 'package:express_driver/domain/entities/job/job_request.dart';
import 'package:express_driver/domain/entities/job/job_settlement.dart';
import 'package:express_driver/domain/entities/job/job_stage.dart';
import 'package:express_driver/domain/entities/job/ongoing_job.dart';
import 'package:express_driver/domain/usecases/auth/pick_document_photo_use_case.dart';
import 'package:express_driver/domain/usecases/auth/pick_photo_params.dart';
import 'package:express_driver/domain/usecases/job/accept_job_params.dart';
import 'package:express_driver/domain/usecases/job/accept_job_use_case.dart';
import 'package:express_driver/domain/usecases/job/advance_job_params.dart';
import 'package:express_driver/domain/usecases/job/advance_job_use_case.dart';
import 'package:express_driver/domain/usecases/job/go_online_use_case.dart';
import 'package:express_driver/domain/usecases/job/open_navigation_use_case.dart';
import 'package:express_driver/domain/usecases/job/rate_client_params.dart';
import 'package:express_driver/domain/usecases/job/rate_client_use_case.dart';
import 'package:express_driver/domain/usecases/job/read_availability_use_case.dart';
import 'package:express_driver/domain/usecases/job/resume_job_use_case.dart';
import 'package:express_driver/domain/usecases/job/watch_job_requests_params.dart';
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

class MockRate extends Mock implements RateClientUseCase {}

class MockResume extends Mock implements ResumeJobUseCase {}

class MockAvailability extends Mock implements ReadAvailabilityUseCase {}

class MockNavigation extends Mock implements OpenNavigationUseCase {}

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
  late MockRate rate;
  late MockResume resume;
  late MockAvailability availability;
  late MockNavigation navigation;
  late StreamController<Result<JobRequest>> requests;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GeoPoint(0, 0));
    registerFallbackValue(const WatchJobRequestsParams(insulatedBag: false));
    registerFallbackValue(const AcceptJobParams(requestId: '', price: 0));
    registerFallbackValue(const AdvanceJobParams(jobId: ''));
    registerFallbackValue(const PickPhotoParams(source: PhotoSource.camera));
    registerFallbackValue(const RateClientParams(jobId: '', score: 0));
  });
  setUp(() {
    goOnline = MockGoOnline();
    watch = MockWatch();
    accept = MockAccept();
    advance = MockAdvance();
    pick = MockPick();
    rate = MockRate();
    resume = MockResume();
    availability = MockAvailability();
    navigation = MockNavigation();
    when(() => navigation(any())).thenAnswer((_) async => const Success(null));
    when(() => resume(any())).thenAnswer((_) async => const Success(null));
    when(() => rate(any())).thenAnswer((_) async => const Success(null));
    requests = StreamController<Result<JobRequest>>();
    when(() => goOnline(any())).thenAnswer((_) async => const Success(null));
    when(() => watch(any())).thenAnswer((_) => requests.stream);
  });
  tearDown(() => unawaited(requests.close()));

  DispatchBloc build() => DispatchBloc(
    goOnline,
    watch,
    accept,
    advance,
    pick,
    rate,
    resume,
    availability,
    navigation,
  );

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
    'sac isotherme : coché hors ligne, il part avec le passage en ligne',
    build: build,
    act: (b) async {
      b.add(const DispatchInsulatedBagToggled(true));
      await Future<void>.delayed(wait);
      b.add(const DispatchOnlineToggled(true));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.hasInsulatedBag, isTrue);
      verify(
        () => watch(const WatchJobRequestsParams(insulatedBag: true)),
      ).called(1);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'sac isotherme : non modifiable une fois en ligne',
    build: build,
    act: (b) async {
      b.add(const DispatchOnlineToggled(true));
      await Future<void>.delayed(wait);
      b.add(const DispatchInsulatedBagToggled(true));
    },
    wait: wait,
    verify: (b) => expect(b.state.hasInsulatedBag, isFalse),
  );

  blocTest<DispatchBloc, DispatchState>(
    'course annulée par le client : échec affiché puis retour en attente',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(() => advance(any())).thenAnswer(
        (_) async => const ErrorResult(RideClosedFailure('cancelled')),
      );
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      b.add(const DispatchJobAdvanced());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.waiting);
      expect(b.state.request, isNull);
    },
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
              ? const JobProgress(stage: JobStage.toDropoff, requiresCode: true)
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
      expect(b.state.needsProof, isTrue);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      expect(b.state.status, DispatchStatus.delivered);
      expect(b.state.settlement?.netEarnings, 1900);
      // Sans note, le décompte reste affiché.
      b.add(const DispatchJobFinished());
      await Future<void>.delayed(wait);
      expect(b.state.status, DispatchStatus.delivered);
      b.add(const DispatchClientRated(4));
      b.add(const DispatchJobFinished());
    },
    wait: wait,
    verify: (b) {
      verify(
        () => rate(const RateClientParams(jobId: 'job-1', score: 4)),
      ).called(1);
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

  blocTest<DispatchBloc, DispatchState>(
    'note non envoyée : le décompte reste affiché avec l’erreur',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(() => advance(any())).thenAnswer(
        (_) async => const Success(
          JobProgress(
            stage: JobStage.delivered,
            settlement: JobSettlement(cashCollected: 2000, commission: 200),
          ),
        ),
      );
      when(
        () => rate(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      b.add(const DispatchClientRated(5));
      b.add(const DispatchJobFinished());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.delivered);
      expect(b.state.failure, const NetworkFailure());
      expect(b.state.clientRating, 5);
      expect(b.state.isRating, isFalse);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'en ligne : une course restée ouverte reprend à son étape',
    build: () {
      when(() => resume(any())).thenAnswer(
        (_) async => const Success(
          OngoingJob(
            request: request,
            progress: JobProgress(stage: JobStage.toDropoff),
            price: 2300,
          ),
        ),
      );
      return build();
    },
    act: (b) async {
      b.add(const DispatchOnlineToggled(true));
      await Future<void>.delayed(wait);
      // Une demande reçue pendant la course n'est pas proposée.
      requests.add(const Success(request));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.ongoing);
      expect(b.state.stage, JobStage.toDropoff);
      expect(b.state.counterPrice, 2300);
      expect(b.state.request, request);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'l’écoute arrêtée sur une erreur montre le livreur hors ligne',
    build: build,
    act: (b) async {
      b.add(const DispatchOnlineToggled(true));
      await Future<void>.delayed(wait);
      requests.add(const ErrorResult(ForbiddenFailure()));
      await requests.close();
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.offline);
      expect(b.state.isOnline, isFalse);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'une coupure pendant la course garde la course affichée',
    build: () {
      when(() => resume(any())).thenAnswer(
        (_) async => const Success(
          OngoingJob(
            request: request,
            progress: JobProgress(stage: JobStage.toPickup),
            price: 2000,
          ),
        ),
      );
      return build();
    },
    act: (b) async {
      b.add(const DispatchOnlineToggled(true));
      await Future<void>.delayed(wait);
      requests.add(const ErrorResult(NetworkFailure()));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.ongoing);
      expect(b.state.request, request);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'au démarrage, un livreur resté en ligne le redevient avec son sac',
    build: () {
      when(() => availability(any())).thenAnswer(
        (_) async => const Success(
          DriverAvailability(online: true, hasInsulatedBag: true),
        ),
      );
      return build();
    },
    act: (b) => b.add(const DispatchStarted()),
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.waiting);
      expect(b.state.hasInsulatedBag, isTrue);
      verify(
        () => watch(const WatchJobRequestsParams(insulatedBag: true)),
      ).called(1);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'au démarrage, un livreur hors ligne le reste',
    build: () {
      when(() => availability(any())).thenAnswer(
        (_) async => const Success(
          DriverAvailability(online: false, hasInsulatedBag: false),
        ),
      );
      return build();
    },
    act: (b) => b.add(const DispatchStarted()),
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.offline);
      verifyNever(() => goOnline(any()));
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'le même refus se signale à chaque appui',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(() => advance(any())).thenAnswer(
        (_) async => const ErrorResult(
          TooFarFailure(distanceMeters: 9800, maximumMeters: 150),
        ),
      );
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      final refusals = <DispatchState>[];
      final sub = b.stream
          .where((s) => s.failure is TooFarFailure)
          .listen(refusals.add);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      await sub.cancel();
      expect(refusals, hasLength(2));
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.ongoing);
      expect(b.state.isAdvancing, isFalse);
      verify(() => advance(any())).called(2);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'itinéraire : vers le retrait, puis vers la livraison',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(() => advance(any())).thenAnswer(
        (_) async => const Success(JobProgress(stage: JobStage.toDropoff)),
      );
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      b.add(const DispatchNavigationRequested());
      await Future<void>.delayed(wait);
      b.add(const DispatchJobAdvanced());
      await Future<void>.delayed(wait);
      b.add(const DispatchNavigationRequested());
    },
    wait: wait,
    verify: (_) {
      verifyInOrder([
        () => navigation(request.pickup),
        () => navigation(request.dropoff),
      ]);
    },
  );

  blocTest<DispatchBloc, DispatchState>(
    'aucune application de navigation : échec signalé, course gardée',
    build: () {
      when(() => accept(any())).thenAnswer((_) async => const Success(null));
      when(
        () => navigation(any()),
      ).thenAnswer((_) async => const ErrorResult(NotFoundFailure()));
      return build();
    },
    act: (b) async {
      await receive(b);
      b.add(const DispatchRequestAccepted());
      await Future<void>.delayed(wait);
      b.add(const DispatchNavigationRequested());
    },
    wait: wait,
    verify: (b) {
      expect(b.state.status, DispatchStatus.ongoing);
      expect(b.state.failure, const NotFoundFailure());
    },
  );
}
