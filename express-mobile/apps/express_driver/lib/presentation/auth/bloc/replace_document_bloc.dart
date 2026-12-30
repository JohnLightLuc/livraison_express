import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/document_kind.dart';
import '../../../domain/entities/auth/document_replacement.dart';
import '../../../domain/entities/auth/photo_source.dart';
import '../../../domain/usecases/auth/pick_document_photo_use_case.dart';
import '../../../domain/usecases/auth/pick_photo_params.dart';
import '../../../domain/usecases/auth/replace_document_use_case.dart';
import 'replace_document_event.dart';
import 'replace_document_state.dart';
import 'replace_document_status.dart';

/// BLoC du renvoi des documents refusés, un document à la fois.
///
/// Un envoi réussi met la session à jour : le document quitte la liste des refus.
@injectable
class ReplaceDocumentBloc
    extends Bloc<ReplaceDocumentEvent, ReplaceDocumentState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  ReplaceDocumentBloc(this._replace, this._pickPhoto)
    : super(const ReplaceDocumentState()) {
    // Une seule file : une photo ou une date ne change jamais pendant un envoi.
    on<ReplaceDocumentEvent>(_onEvent, transformer: droppable());
  }

  final ReplaceDocumentUseCase _replace;
  final PickDocumentPhotoUseCase _pickPhoto;

  Future<void> _onEvent(
    ReplaceDocumentEvent event,
    Emitter<ReplaceDocumentState> emit,
  ) async {
    switch (event) {
      case ReplaceDocumentPhotoRequested():
        await _onPhotoRequested(event, emit);
      case ReplaceDocumentExpirySet(:final kind, :final date):
        emit(
          state.copyWith(
            status: ReplaceDocumentStatus.editing,
            expiries: {...state.expiries, kind: date},
          ),
        );
      case ReplaceDocumentSubmitted(:final kind):
        await _onSubmitted(kind, emit);
    }
  }

  Future<void> _onPhotoRequested(
    ReplaceDocumentPhotoRequested event,
    Emitter<ReplaceDocumentState> emit,
  ) async {
    emit(state.copyWith(status: ReplaceDocumentStatus.editing));
    final result = await _pickPhoto(
      PickPhotoParams(
        source: event.source,
        frontCamera:
            event.kind == DocumentKind.photo &&
            event.source == PhotoSource.camera,
      ),
    );
    switch (result) {
      case Success(:final value):
        if (value == null) return;
        emit(state.copyWith(photos: {...state.photos, event.kind: value}));
      case ErrorResult(:final failure):
        emit(
          state.copyWith(
            status: ReplaceDocumentStatus.failure,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _onSubmitted(
    DocumentKind kind,
    Emitter<ReplaceDocumentState> emit,
  ) async {
    if (!state.canSend(kind)) return;
    emit(state.copyWith(status: ReplaceDocumentStatus.sending, sending: kind));
    final result = await _replace(
      DocumentReplacement(
        kind: kind,
        photoPath: state.photos[kind]!,
        expiry: state.expiries[kind],
      ),
    );
    switch (result) {
      case Success():
        // Un nouveau refus du même document doit repartir de zéro.
        emit(
          state.copyWith(
            status: ReplaceDocumentStatus.sent,
            photos: {...state.photos}..remove(kind),
            expiries: {...state.expiries}..remove(kind),
          ),
        );
      case ErrorResult(:final failure):
        emit(
          state.copyWith(
            status: ReplaceDocumentStatus.failure,
            failure: failure,
          ),
        );
    }
  }
}
