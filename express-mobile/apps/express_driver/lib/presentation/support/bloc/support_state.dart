import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// État du contact avec l'équipe Express.
final class SupportState extends Equatable {
  /// Crée un état ; [failureTick] change à chaque échec pour le signaler à l'écran.
  const SupportState({this.failure, this.failureTick = 0});

  /// Dernier échec d'ouverture.
  final Failure? failure;

  /// Compteur d'échecs (déclenche l'affichage du message).
  final int failureTick;

  @override
  List<Object?> get props => [failure, failureTick];
}
