import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'pending_status.dart';

/// État de la page « dossier en validation ».
final class PendingState extends Equatable {
  /// Crée un état.
  const PendingState({this.status = PendingStatus.waiting, this.failure});

  /// Phase courante.
  final PendingStatus status;

  /// Échec de la simulation.
  final Failure? failure;

  @override
  List<Object?> get props => [status, failure];
}
