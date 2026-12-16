import 'package:equatable/equatable.dart';

/// Demande de code envoyée par SMS.
final class OtpChallenge extends Equatable {
  /// Crée un défi.
  const OtpChallenge({required this.phone, required this.resendAfterSeconds});

  /// Numéro destinataire (10 chiffres).
  final String phone;

  /// Délai avant de pouvoir redemander un code.
  final int resendAfterSeconds;

  @override
  List<Object?> get props => [phone, resendAfterSeconds];
}
