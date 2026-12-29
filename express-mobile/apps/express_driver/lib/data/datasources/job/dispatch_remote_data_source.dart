import '../../models/job/delivery_proof_model.dart';
import '../../models/job/driver_availability_model.dart';
import '../../models/job/job_progress_model.dart';
import '../../models/job/job_request_model.dart';
import '../../models/job/ongoing_job_model.dart';

/// Appels distants de la distribution des courses.
abstract interface class DispatchRemoteDataSource {
  /// Demandes reçues tant qu'il y a un abonné ; [insulatedBag] dit si le livreur a un sac isotherme.
  Stream<JobRequestModel> watchRequests({required bool insulatedBag});

  /// Disponibilité enregistrée par le serveur.
  Future<DriverAvailabilityModel> availability();

  /// Course acceptée et pas encore livrée, s'il y en a une.
  Future<OngoingJobModel?> ongoing();

  /// Accepte la demande [requestId] au prix [price].
  Future<void> accept({required String requestId, required int price});

  /// Passe la course [jobId] à l'étape suivante.
  Future<JobProgressModel> advance(String jobId, {DeliveryProofModel? proof});

  /// Note le client de la course livrée [jobId], de 1 à 5.
  Future<void> rateClient({required String jobId, required int score});
}
