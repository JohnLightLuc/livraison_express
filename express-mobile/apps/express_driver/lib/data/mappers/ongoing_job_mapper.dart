import '../../domain/entities/job/ongoing_job.dart';
import '../models/job/ongoing_job_model.dart';
import 'job_progress_mapper.dart';
import 'job_request_mapper.dart';

/// Convertit [OngoingJobModel] en [OngoingJob].
abstract final class OngoingJobMapper {
  /// Entité métier.
  static OngoingJob toEntity(OngoingJobModel model) => OngoingJob(
    request: JobRequestMapper.toEntity(model.request),
    progress: JobProgressMapper.toEntity(model.progress),
    price: model.price,
  );
}
