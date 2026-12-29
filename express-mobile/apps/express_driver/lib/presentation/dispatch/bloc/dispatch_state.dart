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
    this.hasInsulatedBag = false,
    this.requiresCode = false,
    this.requiresPhoto = false,
    this.clientRating = 0,
    this.isRating = false,
    this.isAdvancing = false,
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

  /// Vrai si le livreur a un sac isotherme.
  final bool hasInsulatedBag;

  /// Vrai si la livraison exige le code du destinataire.
  final bool requiresCode;

  /// Vrai si la livraison exige une photo du colis.
  final bool requiresPhoto;

  /// Note donnée au client après la livraison (0 : pas encore choisie).
  final int clientRating;

  /// Vrai pendant l'envoi de la note.
  final bool isRating;

  /// Vrai pendant le passage à l'étape suivante (retrait, livraison).
  final bool isAdvancing;

  /// Vrai si la livraison demande une preuve (code ou photo).
  bool get needsProof => requiresCode || requiresPhoto;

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
    bool? hasInsulatedBag,
    bool? requiresCode,
    bool? requiresPhoto,
    int? clientRating,
    bool? isRating,
    bool? isAdvancing,
  }) => DispatchState(
    status: status ?? this.status,
    request: clearRequest ? null : request ?? this.request,
    counterPrice: counterPrice ?? this.counterPrice,
    stage: stage ?? this.stage,
    settlement: settlement ?? this.settlement,
    proofPhotoPath: proofPhotoPath ?? this.proofPhotoPath,
    failure: failure,
    hasInsulatedBag: hasInsulatedBag ?? this.hasInsulatedBag,
    requiresCode: requiresCode ?? this.requiresCode,
    requiresPhoto: requiresPhoto ?? this.requiresPhoto,
    clientRating: clientRating ?? this.clientRating,
    isRating: isRating ?? this.isRating,
    isAdvancing: isAdvancing ?? this.isAdvancing,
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
    hasInsulatedBag,
    requiresCode,
    requiresPhoto,
    clientRating,
    isRating,
    isAdvancing,
  ];
}
