part of 'dispatch_event.dart';

/// Le livreur indique s'il a un sac isotherme.
final class DispatchInsulatedBagToggled extends DispatchEvent {
  /// Crée l'événement.
  const DispatchInsulatedBagToggled(this.hasBag);

  /// Vrai si le livreur a un sac isotherme.
  final bool hasBag;

  @override
  List<Object?> get props => [hasBag];
}
