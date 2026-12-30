import '../../domain/entities/auth/document_kind.dart';
import '../../domain/entities/auth/document_status.dart';
import '../../domain/entities/auth/driver_document.dart';
import '../models/auth/driver_document_model.dart';

/// Convertit [DriverDocumentModel] en [DriverDocument].
abstract final class DriverDocumentMapper {
  /// Entité métier ; `null` si l'application ne connaît pas ce document ou ce statut.
  static DriverDocument? toEntity(DriverDocumentModel model) {
    final kind = DocumentKind.fromCode(model.typeCode);
    final status = DocumentStatus.fromCode(model.statusCode);
    if (kind == null || status == null) return null;
    return DriverDocument(
      kind: kind,
      status: status,
      rejectionReason: model.rejectionReason,
    );
  }
}
