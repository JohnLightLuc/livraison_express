import '../../domain/entities/support/support_contacts.dart';
import '../models/support/support_contacts_model.dart';

/// Convertit [SupportContactsModel] en [SupportContacts].
abstract final class SupportContactsMapper {
  /// Entité métier.
  static SupportContacts toEntity(SupportContactsModel model) =>
      SupportContacts(
        phone: model.phone,
        whatsapp: model.whatsapp,
        email: model.email,
        hours: model.hours,
      );
}
