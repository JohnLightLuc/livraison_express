import '../../models/job/delivery_proof_model.dart';
import '../../models/job/job_progress_model.dart';
import '../../models/job/job_request_model.dart';

/// Appels distants de la distribution des courses.
abstract interface class DispatchRemoteDataSource {
  /// Demandes reçues tant qu'il y a un abonné.
  Stream<JobRequestModel> watchRequests();

  /// Accepte la demande [requestId] au prix [price].
  Future<void> accept({required String requestId, required int price});

  /// Passe la course [jobId] à l'étape suivante.
  Future<JobProgressModel> advance(String jobId, {DeliveryProofModel? proof});
}
