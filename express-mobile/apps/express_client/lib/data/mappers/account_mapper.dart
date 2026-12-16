import 'package:core/core.dart';

import '../../domain/entities/auth/account.dart';
import '../models/auth/account_model.dart';

/// Convertit [AccountModel] en [Account].
abstract final class AccountMapper {
  /// Entité métier ; un statut inconnu retombe sur [AccountStatus.active].
  static Account toEntity(AccountModel model) => Account(
    id: model.id,
    phone: model.phone,
    status: AccountStatus.fromCode(model.statusCode) ?? AccountStatus.active,
    firstName: model.firstName,
    lastName: model.lastName,
    blockReason: model.blockReason,
  );
}
