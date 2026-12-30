import 'package:core/core.dart';

import '../../domain/entities/auth/account.dart';
import '../../domain/entities/auth/driver_zone.dart';
import '../../domain/entities/auth/vehicle_kind.dart';
import '../models/auth/account_model.dart';
import 'driver_document_mapper.dart';

/// Convertit [AccountModel] en [Account].
abstract final class AccountMapper {
  /// Entité métier ; un statut inconnu retombe sur [AccountStatus.pending].
  static Account toEntity(AccountModel model) => Account(
    id: model.id,
    phone: model.phone,
    status: AccountStatus.fromCode(model.statusCode) ?? AccountStatus.pending,
    firstName: model.firstName,
    lastName: model.lastName,
    zone: DriverZone.fromCode(model.zoneCode),
    vehicle: VehicleKind.fromCode(model.vehicleCode),
    blockReason: model.blockReason,
    agencyCode: model.agencyCode,
    documents: [
      for (final document in model.documents)
        ?DriverDocumentMapper.toEntity(document),
    ],
  );
}
