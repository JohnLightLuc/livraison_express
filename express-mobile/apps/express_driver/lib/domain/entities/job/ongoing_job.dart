import 'package:equatable/equatable.dart';

import 'job_progress.dart';
import 'job_request.dart';

/// Course déjà acceptée et pas encore livrée (reprise après un redémarrage).
final class OngoingJob extends Equatable {
  /// Crée la course.
  const OngoingJob({
    required this.request,
    required this.progress,
    required this.price,
  });

  /// Trajet de la course.
  final JobRequest request;

  /// Étape atteinte et preuves exigées.
  final JobProgress progress;

  /// Prix convenu, à encaisser en espèces.
  final int price;

  @override
  List<Object?> get props => [request, progress, price];
}
