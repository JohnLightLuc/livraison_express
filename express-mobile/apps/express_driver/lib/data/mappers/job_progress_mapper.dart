import '../../domain/entities/job/job_progress.dart';
import '../../domain/entities/job/job_settlement.dart';
import '../../domain/entities/job/job_stage.dart';
import '../models/job/job_progress_model.dart';

/// Convertit [JobProgressModel] en [JobProgress].
abstract final class JobProgressMapper {
  /// Entité métier ; une étape inconnue retombe sur [JobStage.toPickup].
  static JobProgress toEntity(JobProgressModel model) {
    final cash = model.cashCollected;
    final commission = model.commission;
    return JobProgress(
      stage: JobStage.fromCode(model.stageCode) ?? JobStage.toPickup,
      settlement: cash == null || commission == null
          ? null
          : JobSettlement(cashCollected: cash, commission: commission),
      requiresCode: model.requiresCode,
      requiresPhoto: model.requiresPhoto,
    );
  }
}
