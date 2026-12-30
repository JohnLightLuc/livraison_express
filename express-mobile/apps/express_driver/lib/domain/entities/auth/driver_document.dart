import 'package:equatable/equatable.dart';

import 'document_kind.dart';
import 'document_status.dart';

/// Document envoyé par le livreur et son état de vérification.
final class DriverDocument extends Equatable {
  /// Crée un document.
  const DriverDocument({
    required this.kind,
    required this.status,
    this.rejectionReason,
  });

  /// Nature du document.
  final DocumentKind kind;

  /// Avancement de la vérification.
  final DocumentStatus status;

  /// Motif du refus, rédigé par Express.
  final String? rejectionReason;

  @override
  List<Object?> get props => [kind, status, rejectionReason];
}
