import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/document_kind.dart';
import 'replace_document_status.dart';

/// État du renvoi des documents refusés.
final class ReplaceDocumentState extends Equatable {
  /// Crée un état.
  const ReplaceDocumentState({
    this.status = ReplaceDocumentStatus.editing,
    this.photos = const {},
    this.expiries = const {},
    this.sending,
    this.failure,
  });

  /// Phase courante.
  final ReplaceDocumentStatus status;

  /// Nouvelles photos (chemin local par document).
  final Map<DocumentKind, String> photos;

  /// Nouvelles dates d'expiration.
  final Map<DocumentKind, DateTime> expiries;

  /// Document en cours d'envoi.
  final DocumentKind? sending;

  /// Échec de la photo ou de l'envoi.
  final Failure? failure;

  /// Vrai si [kind] a tout ce qu'il faut et qu'aucun envoi n'est en cours.
  bool canSend(DocumentKind kind) =>
      sending == null &&
      photos.containsKey(kind) &&
      (!kind.requiresExpiry || expiries.containsKey(kind));

  /// Copie ; [sending] et [failure] retombent à `null` sauf s'ils sont fournis.
  ReplaceDocumentState copyWith({
    ReplaceDocumentStatus? status,
    Map<DocumentKind, String>? photos,
    Map<DocumentKind, DateTime>? expiries,
    DocumentKind? sending,
    Failure? failure,
  }) => ReplaceDocumentState(
    status: status ?? this.status,
    photos: photos ?? this.photos,
    expiries: expiries ?? this.expiries,
    sending: sending,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, photos, expiries, sending, failure];
}
