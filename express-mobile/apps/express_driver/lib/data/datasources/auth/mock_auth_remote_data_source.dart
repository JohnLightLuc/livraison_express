import 'package:injectable/injectable.dart';

import '../../models/auth/account_model.dart';
import '../../models/auth/driver_document_model.dart';
import '../../models/auth/otp_challenge_model.dart';
import 'auth_remote_data_source.dart';
import 'invalid_code_exception.dart';
import 'mock_latency.dart';
import 'rate_limited_exception.dart';

/// Simulacre du serveur d'authentification (le backend n'est pas opérationnel).
///
/// Numéros de test : se terminant par `11` = livreur actif, `77` = dossier en
/// validation, `66` = document refusé, `00` = compte bloqué, `13` = trop de demandes ; tout autre
/// numéro = nouveau livreur. Le code `0000` est refusé, tout autre est accepté.
@lazySingleton
class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  final Map<String, AccountModel> _accounts = {};

  @override
  Future<OtpChallengeModel> requestOtp(String phone) async {
    await Future<void>.delayed(kMockLatency);
    if (phone.endsWith('13')) throw const RateLimitedException();
    return OtpChallengeModel(phone: phone, resendAfter: 30);
  }

  @override
  Future<AccountModel> verifyOtp({
    required String phone,
    required String code,
  }) async {
    await Future<void>.delayed(kMockLatency);
    if (code == '0000') throw const InvalidCodeException();
    return _accounts.putIfAbsent(phone, () => _seed(phone));
  }

  @override
  Future<AccountModel> submitApplication({
    required String accountId,
    required String firstName,
    required String lastName,
    required String zoneCode,
    required String vehicleCode,
    required Map<String, String> documentPaths,
    required Map<String, String> expiryDates,
  }) async {
    await Future<void>.delayed(kMockLatency);
    return _update(
      accountId,
      (a) => a.copyWith(
        statusCode: 'pending',
        firstName: firstName,
        lastName: lastName,
        zoneCode: zoneCode,
        vehicleCode: vehicleCode,
      ),
    );
  }

  @override
  Future<AccountModel> replaceDocument({
    required String documentCode,
    required String photoPath,
    String? expiryDate,
  }) async {
    await Future<void>.delayed(kMockLatency);
    return _update(
      _accounts.values.last.id,
      (a) => a.copyWith(
        documents: [
          for (final document in a.documents)
            document.typeCode == documentCode
                ? DriverDocumentModel(
                    typeCode: documentCode,
                    statusCode: 'pending',
                  )
                : document,
        ],
      ),
    );
  }

  AccountModel _update(
    String accountId,
    AccountModel Function(AccountModel) change,
  ) {
    final entry = _accounts.entries.firstWhere((e) => e.value.id == accountId);
    final updated = change(entry.value);
    _accounts[entry.key] = updated;
    return updated;
  }

  AccountModel _seed(String phone) {
    final id = 'driver-$phone';
    if (phone.endsWith('00')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'blocked',
        firstName: 'Yves',
        lastName: 'Tano',
        zoneCode: 'abobo',
        vehicleCode: 'moto',
        blockReason: 'Document expiré : l\'assurance du véhicule.',
      );
    }
    if (phone.endsWith('11')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'active',
        firstName: 'Kouassi',
        lastName: 'Yao',
        zoneCode: 'cocody',
        vehicleCode: 'moto',
      );
    }
    if (phone.endsWith('77')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'pending',
        firstName: 'Seydou',
        lastName: 'Ouattara',
        zoneCode: 'yopougon',
        vehicleCode: 'moto',
      );
    }
    if (phone.endsWith('66')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'pending',
        firstName: 'Seydou',
        lastName: 'Ouattara',
        zoneCode: 'yopougon',
        vehicleCode: 'moto',
        documents: const [
          DriverDocumentModel(
            typeCode: 'license',
            statusCode: 'rejected',
            rejectionReason: 'Photo floue',
          ),
        ],
      );
    }
    return AccountModel(id: id, phone: phone, statusCode: 'pending');
  }

  @override
  /// Le simulacre valide le dossier dès qu'il est relu.
  Future<AccountModel> fetchAccount() async {
    await Future<void>.delayed(kMockLatency);
    final last = _accounts.values.last;
    return last.statusCode == 'pending' &&
            last.firstName.isNotEmpty &&
            last.documents.every((d) => d.statusCode != 'rejected')
        ? _update(last.id, (a) => a.copyWith(statusCode: 'active'))
        : last;
  }

  @override
  Future<void> revokeSession() async {}
}
