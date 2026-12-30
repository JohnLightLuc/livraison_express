import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact/contact_picker.dart';

/// Implémentation de [ContactRepository] : convertit les échecs en [Failure].
@LazySingleton(as: ContactRepository)
class ContactRepositoryImpl implements ContactRepository {
  /// Crée le repository.
  const ContactRepositoryImpl(this._picker);

  final ContactPicker _picker;

  @override
  Future<Result<String?>> pickPhone() async {
    try {
      final phone = await _picker.pickPhone();
      return Success(phone == null ? null : displayCiPhone(phone));
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
