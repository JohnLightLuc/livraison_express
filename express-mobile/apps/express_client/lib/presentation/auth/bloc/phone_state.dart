import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/otp_challenge.dart';
import 'phone_status.dart';

/// État de la saisie du numéro de téléphone.
final class PhoneState extends Equatable {
  /// Crée un état.
  const PhoneState({
    this.status = PhoneStatus.initial,
    this.phone = '',
    this.challenge,
    this.failure,
  });

  /// Phase courante.
  final PhoneStatus status;

  /// Chiffres saisis (10 au plus).
  final String phone;

  /// Défi renvoyé quand le code est envoyé.
  final OtpChallenge? challenge;

  /// Échec de l'envoi.
  final Failure? failure;

  /// Envoi en cours : saisie bloquée.
  bool get isBusy => status == PhoneStatus.sending;

  /// Le numéro est complet et aucun envoi n'est en cours.
  bool get canSubmit => isValidCiPhone(phone) && !isBusy;

  /// Copie ; [challenge] et [failure] retombent à `null` sauf s'ils sont fournis.
  PhoneState copyWith({
    PhoneStatus? status,
    String? phone,
    OtpChallenge? challenge,
    Failure? failure,
  }) => PhoneState(
    status: status ?? this.status,
    phone: phone ?? this.phone,
    challenge: challenge,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, phone, challenge, failure];
}
