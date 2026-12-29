import 'package:injectable/injectable.dart';

import '../../models/job/delivery_proof_model.dart';
import '../../models/job/driver_availability_model.dart';
import '../../models/job/geo_point_model.dart';
import '../../models/job/job_progress_model.dart';
import '../../models/job/job_request_model.dart';
import '../../models/job/ongoing_job_model.dart';
import '../auth/mock_latency.dart';
import 'dispatch_remote_data_source.dart';
import 'mock_driver_store.dart';

/// Simulacre de la distribution des courses : une demande toutes les 10 s.
@lazySingleton
class MockDispatchRemoteDataSource implements DispatchRemoteDataSource {
  /// Crée le simulacre.
  MockDispatchRemoteDataSource(this._store);

  final MockDriverStore _store;
  final Map<String, int> _prices = {};
  final Map<String, int> _steps = {};

  static const Duration _firstRequest = Duration(seconds: 4);
  static const Duration _betweenRequests = Duration(seconds: 12);
  static const int _answerSeconds = 20;
  static const int _commissionPercent = 10;
  static const int _commissionStep = 25;

  static const List<JobRequestModel> _script = [
    JobRequestModel(
      id: 'job-1',
      pickupName: 'Angré 8e tranche',
      dropoffName: 'Plateau Cathédrale',
      pickup: GeoPointModel(5.4067, -3.9936),
      dropoff: GeoPointModel(5.3239, -4.0194),
      distanceKm: 12.4,
      durationMinutes: 34,
      clientPrice: 2000,
      needsInsulatedBag: false,
      expiresInSeconds: _answerSeconds,
    ),
    JobRequestModel(
      id: 'job-2',
      pickupName: 'Riviera Palmeraie',
      dropoffName: 'Marcory Zone 4',
      pickup: GeoPointModel(5.3834, -3.9786),
      dropoff: GeoPointModel(5.2933, -3.9833),
      distanceKm: 11.6,
      durationMinutes: 31,
      clientPrice: 1750,
      needsInsulatedBag: true,
      expiresInSeconds: _answerSeconds,
    ),
    JobRequestModel(
      id: 'job-3',
      pickupName: 'Yopougon Siporex',
      dropoffName: 'Abobo Gare',
      pickup: GeoPointModel(5.3417, -4.0889),
      dropoff: GeoPointModel(5.4167, -4.0167),
      distanceKm: 13.2,
      durationMinutes: 38,
      clientPrice: 2150,
      needsInsulatedBag: false,
      expiresInSeconds: _answerSeconds,
    ),
  ];

  @override
  Stream<JobRequestModel> watchRequests({required bool insulatedBag}) async* {
    var i = 0;
    await Future<void>.delayed(_firstRequest);
    while (true) {
      final base = _script[i % _script.length];
      yield JobRequestModel(
        id: '${base.id}-$i',
        pickupName: base.pickupName,
        dropoffName: base.dropoffName,
        pickup: base.pickup,
        dropoff: base.dropoff,
        distanceKm: base.distanceKm,
        durationMinutes: base.durationMinutes,
        clientPrice: base.clientPrice,
        needsInsulatedBag: base.needsInsulatedBag,
        expiresInSeconds: base.expiresInSeconds,
      );
      i++;
      await Future<void>.delayed(_betweenRequests);
    }
  }

  @override
  Future<void> accept({required String requestId, required int price}) async {
    await Future<void>.delayed(kMockLatency ~/ 2);
    _prices[requestId] = price;
    _steps[requestId] = 0;
  }

  @override
  Future<JobProgressModel> advance(
    String jobId, {
    DeliveryProofModel? proof,
  }) async {
    await Future<void>.delayed(kMockLatency ~/ 2);
    final step = (_steps[jobId] ?? 0) + 1;
    _steps[jobId] = step;
    if (step < 2) return const JobProgressModel(stageCode: 'to_dropoff');
    final cash = _prices[jobId] ?? 0;
    final commission =
        (cash * _commissionPercent / 100 / _commissionStep).round() *
        _commissionStep;
    _store.settle(cash: cash, commission: commission);
    return JobProgressModel(
      stageCode: 'delivered',
      cashCollected: cash,
      commission: commission,
    );
  }

  @override
  Future<DriverAvailabilityModel> availability() async =>
      const DriverAvailabilityModel(online: false, hasInsulatedBag: false);

  @override
  Future<OngoingJobModel?> ongoing() async => null;

  @override
  Future<void> rateClient({required String jobId, required int score}) =>
      Future<void>.delayed(kMockLatency ~/ 2);
}
