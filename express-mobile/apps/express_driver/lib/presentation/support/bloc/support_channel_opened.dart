part of 'support_event.dart';

/// L'utilisateur veut joindre l'équipe Express.
final class SupportChannelOpened extends SupportEvent {
  /// Crée l'événement.
  const SupportChannelOpened(this.channel);

  /// Moyen de contact choisi.
  final SupportChannel channel;

  @override
  List<Object?> get props => [channel];
}
