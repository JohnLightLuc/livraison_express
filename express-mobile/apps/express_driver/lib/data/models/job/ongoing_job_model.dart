import 'job_progress_model.dart';
import 'job_request_model.dart';

/// Course déjà acceptée et pas encore livrée, telle que renvoyée par l'API.
final class OngoingJobModel {
  /// Crée le modèle.
  const OngoingJobModel({
    required this.request,
    required this.progress,
    required this.price,
  });

  /// Trajet de la course.
  final JobRequestModel request;

  /// Étape atteinte et preuves exigées.
  final JobProgressModel progress;

  /// Prix convenu, à encaisser en espèces.
  final int price;
}
