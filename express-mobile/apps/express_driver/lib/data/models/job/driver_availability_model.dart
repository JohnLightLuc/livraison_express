/// Disponibilité du livreur telle que renvoyée par l'API.
final class DriverAvailabilityModel {
  /// Crée le modèle.
  const DriverAvailabilityModel({
    required this.online,
    required this.hasInsulatedBag,
  });

  /// En ligne.
  final bool online;

  /// Sac isotherme déclaré.
  final bool hasInsulatedBag;
}
