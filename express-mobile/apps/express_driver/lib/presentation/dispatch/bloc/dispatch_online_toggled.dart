part of 'dispatch_event.dart';

/// Le livreur passe en ligne ou hors ligne.
final class DispatchOnlineToggled extends DispatchEvent {
  /// Crée l'événement.
  const DispatchOnlineToggled(this.online);

  /// Valeur de online.
  final bool online;

  @override
  List<Object?> get props => [online];
}
