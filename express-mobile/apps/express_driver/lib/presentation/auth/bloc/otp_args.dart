import 'package:equatable/equatable.dart';

/// Données transmises à l'écran du code (via `extra`, jamais dans l'URL).
final class OtpArgs extends Equatable {
  /// Crée les arguments.
  const OtpArgs({required this.phone, required this.resendSeconds});

  /// Numéro (10 chiffres).
  final String phone;

  /// Délai avant de pouvoir redemander un code.
  final int resendSeconds;

  @override
  List<Object?> get props => [phone, resendSeconds];
}
