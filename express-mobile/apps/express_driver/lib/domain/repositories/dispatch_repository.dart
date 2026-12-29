import 'package:core/core.dart';

import '../entities/job/delivery_proof.dart';
import '../entities/job/driver_availability.dart';
import '../entities/job/job_progress.dart';
import '../entities/job/job_request.dart';
import '../entities/job/ongoing_job.dart';

/// Demandes de course, acceptation et avancement d'une course.
abstract interface class DispatchRepository {
  /// Demandes reçues tant que le livreur est en ligne ; [insulatedBag] dit s'il a un sac isotherme.
  Stream<Result<JobRequest>> watchRequests({required bool insulatedBag});

  /// Disponibilité enregistrée par le serveur.
  Future<Result<DriverAvailability>> availability();

  /// Course acceptée et pas encore livrée, s'il y en a une.
  Future<Result<OngoingJob?>> ongoing();

  /// Accepte la demande [requestId] au prix [price] (contre-offre si différent).
  Future<Result<void>> accept({required String requestId, required int price});

  /// Passe la course [jobId] à l'étape suivante.
  Future<Result<JobProgress>> advance(String jobId, {DeliveryProof? proof});

  /// Note le client de la course livrée [jobId], de 1 à 5.
  Future<Result<void>> rateClient({required String jobId, required int score});
}
