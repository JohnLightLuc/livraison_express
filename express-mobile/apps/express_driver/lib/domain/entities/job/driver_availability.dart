import 'package:equatable/equatable.dart';

/// Disponibilité du livreur enregistrée par le serveur.
final class DriverAvailability extends Equatable {
  /// Crée la disponibilité.
  const DriverAvailability({
    required this.online,
    required this.hasInsulatedBag,
  });

  /// Vrai si le livreur était en ligne (il le reste après un redémarrage).
  final bool online;

  /// Vrai si le livreur a déclaré un sac isotherme.
  final bool hasInsulatedBag;

  @override
  List<Object?> get props => [online, hasInsulatedBag];
}
