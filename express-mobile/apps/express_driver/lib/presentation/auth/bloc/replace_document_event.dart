import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/document_kind.dart';
import '../../../domain/entities/auth/photo_source.dart';

part 'replace_document_expiry_set.dart';
part 'replace_document_photo_requested.dart';
part 'replace_document_submitted.dart';

sealed class ReplaceDocumentEvent extends Equatable {
  const ReplaceDocumentEvent();

  @override
  List<Object?> get props => const [];
}
