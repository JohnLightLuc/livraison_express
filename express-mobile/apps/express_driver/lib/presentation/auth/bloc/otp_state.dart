import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'otp_status.dart';

/// État de l'écran du code.
final class OtpState extends Equatable {
  /// Crée un état.
  const OtpState({
    this.status = OtpStatus.idle,
    this.phone = '',
    this.code = '',
    this.secondsLeft = 0,
    this.errorTick = 0,
    this.resendCount = 0,
    this.failure,
  });

  /// Longueur du code.
  static const int codeLength = 4;

  /// Phase courante.
  final OtpStatus status;

  /// Numéro destinataire.
  final String phone;

  /// Chiffres saisis.
  final String code;

  /// Secondes restantes avant un nouvel envoi.
  final int secondsLeft;

  /// Compteur d'erreurs (déclenche la secousse).
  final int errorTick;

  /// Nombre de codes renvoyés (déclenche le toast de confirmation).
  final int resendCount;

  /// Dernier échec.
  final Failure? failure;

  /// Vérification en cours.
  bool get isBusy => status == OtpStatus.verifying;

  /// Un nouvel envoi est possible.
  bool get canResend => secondsLeft == 0 && !isBusy;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  OtpState copyWith({
    OtpStatus? status,
    String? phone,
    String? code,
    int? secondsLeft,
    int? errorTick,
    int? resendCount,
    Failure? failure,
  }) => OtpState(
    status: status ?? this.status,
    phone: phone ?? this.phone,
    code: code ?? this.code,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    errorTick: errorTick ?? this.errorTick,
    resendCount: resendCount ?? this.resendCount,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    phone,
    code,
    secondsLeft,
    errorTick,
    resendCount,
    failure,
  ];
}
