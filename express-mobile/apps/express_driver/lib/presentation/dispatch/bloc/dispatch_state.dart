import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/job/job_request.dart';
import '../../../domain/entities/job/job_settlement.dart';
import '../../../domain/entities/job/job_stage.dart';
import 'dispatch_status.dart';

/// État de l'activité du livreur : disponibilité, demande, course en cours.
final class DispatchState extends Equatable {
  /// Crée un état.
  const DispatchState({
    this.status = DispatchStatus.offline,
    this.request,
    this.counterPrice = 0,
    this.stage = JobStage.toPickup,
    this.settlement,
    this.proofPhotoPath,
    this.failure,
  });

  /// Phase courante.
  final DispatchStatus status;

  /// Demande proposée ou course en cours.
  final JobRequest? request;

  /// Prix proposé par le livreur (égal au prix du client sans contre-offre).
  final int counterPrice;

  /// Étape de la course en cours.
  final JobStage stage;

  /// Décompte de la course livrée.
  final JobSettlement? settlement;

  /// Photo du colis livré, prise par le livreur.
  final String? proofPhotoPath;

  /// Échec du dernier appel.
  final Failure? failure;

  /// Vrai si le prix proposé diffère de celui du client.
  bool get isCounterOffer =>
      request != null && counterPrice != request!.clientPrice;

  /// Vrai si le livreur est disponible (en ligne ou en course).
  bool get isOnline => status != DispatchStatus.offline;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  DispatchState copyWith({
    DispatchStatus? status,
    JobRequest? request,
    bool clearRequest = false,
    int? counterPrice,
    JobStage? stage,
    JobSettlement? settlement,
    String? proofPhotoPath,
    Failure? failure,
  }) => DispatchState(
    status: status ?? this.status,
    request: clearRequest ? null : request ?? this.request,
    counterPrice: counterPrice ?? this.counterPrice,
    stage: stage ?? this.stage,
    settlement: settlement ?? this.settlement,
    proofPhotoPath: proofPhotoPath ?? this.proofPhotoPath,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    request,
    counterPrice,
    stage,
    settlement,
    proofPhotoPath,
    failure,
  ];
}
