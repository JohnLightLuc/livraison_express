import 'package:equatable/equatable.dart';

import '../../entities/job/delivery_proof.dart';

/// Passage à l'étape suivante de la course [jobId].
final class AdvanceJobParams extends Equatable {
  /// Crée les paramètres ; [proof] n'est utile qu'à la livraison.
  const AdvanceJobParams({required this.jobId, this.proof});

  /// Course concernée.
  final String jobId;

  /// Preuve de livraison.
  final DeliveryProof? proof;

  @override
  List<Object?> get props => [jobId, proof];
}
