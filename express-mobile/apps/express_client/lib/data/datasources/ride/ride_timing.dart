/// Rythme du simulacre de course (raccourci dans les tests).
final class RideTiming {
  /// Crée un rythme.
  const RideTiming({
    required this.firstOffer,
    required this.nextOffer,
    required this.tick,
    required this.approachTicks,
    required this.pickupTicks,
    required this.deliveryTicks,
  });

  /// Rythme normal, lisible à l'écran.
  static const RideTiming normal = RideTiming(
    firstOffer: Duration(milliseconds: 2500),
    nextOffer: Duration(milliseconds: 3500),
    tick: Duration(milliseconds: 600),
    approachTicks: 10,
    pickupTicks: 4,
    deliveryTicks: 24,
  );

  /// Délai avant la première offre.
  final Duration firstOffer;

  /// Délai entre deux offres.
  final Duration nextOffer;

  /// Intervalle entre deux positions du livreur.
  final Duration tick;

  /// Positions pendant l'approche du retrait.
  final int approachTicks;

  /// Positions pendant le retrait du colis.
  final int pickupTicks;

  /// Positions pendant la livraison.
  final int deliveryTicks;
}
