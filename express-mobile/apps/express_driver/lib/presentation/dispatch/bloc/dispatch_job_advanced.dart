part of 'dispatch_event.dart';

/// Le livreur passe à l'étape suivante ; [code] est celui donné par le destinataire.
final class DispatchJobAdvanced extends DispatchEvent {
  /// Crée l'événement.
  const DispatchJobAdvanced({this.code});

  /// Code à 4 chiffres de la livraison, s'il a été saisi.
  final String? code;

  @override
  List<Object?> get props => [code];
}
