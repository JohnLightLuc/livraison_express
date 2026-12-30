import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/support/support_contacts.dart';

/// État du contact avec l'équipe Express.
final class SupportState extends Equatable {
  /// Crée un état ; [failureTick] change à chaque échec pour le signaler à l'écran.
  const SupportState({this.contacts, this.failure, this.failureTick = 0});

  /// Coordonnées ; `null` tant qu'elles ne sont pas lues.
  final SupportContacts? contacts;

  /// Dernier échec d'ouverture.
  final Failure? failure;

  /// Compteur d'échecs (déclenche l'affichage du message).
  final int failureTick;

  @override
  List<Object?> get props => [contacts, failure, failureTick];
}
