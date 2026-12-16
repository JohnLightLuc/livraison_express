import 'package:equatable/equatable.dart';

/// Paramètres de vérification d'un code.
final class VerifyOtpParams extends Equatable {
  /// Crée les paramètres.
  const VerifyOtpParams({required this.phone, required this.code});

  /// Numéro (10 chiffres).
  final String phone;

  /// Code saisi.
  final String code;

  @override
  List<Object?> get props => [phone, code];
}
