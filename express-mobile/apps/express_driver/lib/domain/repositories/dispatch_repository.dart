import 'package:core/core.dart';

import '../entities/job/delivery_proof.dart';
import '../entities/job/job_progress.dart';
import '../entities/job/job_request.dart';

/// Demandes de course, acceptation et avancement d'une course.
abstract interface class DispatchRepository {
  /// Demandes reçues tant que le livreur est en ligne.
  Stream<Result<JobRequest>> watchRequests();

  /// Accepte la demande [requestId] au prix [price] (contre-offre si différent).
  Future<Result<void>> accept({required String requestId, required int price});

  /// Passe la course [jobId] à l'étape suivante.
  Future<Result<JobProgress>> advance(String jobId, {DeliveryProof? proof});
}
