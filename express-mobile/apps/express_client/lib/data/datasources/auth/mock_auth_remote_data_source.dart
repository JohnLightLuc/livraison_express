import 'package:injectable/injectable.dart';

import '../../models/auth/account_model.dart';
import '../../models/auth/otp_challenge_model.dart';
import 'auth_remote_data_source.dart';
import 'invalid_code_exception.dart';
import 'mock_latency.dart';
import 'rate_limited_exception.dart';

/// Simulacre du serveur d'authentification (le backend n'est pas opérationnel).
///
/// Numéros de test : se terminant par `11` = client existant, par `00` = compte
/// bloqué, par `13` = trop de demandes ; tout autre numéro = nouveau client.
/// Le code `0000` est refusé ; tout autre code à 4 chiffres est accepté.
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
  Future<AccountModel> completeProfile({
    required String accountId,
    required String firstName,
    required String lastName,
  }) async {
    await Future<void>.delayed(kMockLatency);
    final entry = _accounts.entries.firstWhere((e) => e.value.id == accountId);
    final updated = entry.value.copyWith(
      firstName: firstName,
      lastName: lastName,
    );
    _accounts[entry.key] = updated;
    return updated;
  }

  AccountModel _seed(String phone) {
    final id = 'client-$phone';
    if (phone.endsWith('00')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'blocked',
        firstName: 'Yao',
        lastName: 'Brou',
        blockReason: 'Plusieurs courses signalées comme non payées.',
      );
    }
    if (phone.endsWith('11')) {
      return AccountModel(
        id: id,
        phone: phone,
        statusCode: 'active',
        firstName: 'Awa',
        lastName: 'Diabaté',
      );
    }
    return AccountModel(id: id, phone: phone, statusCode: 'active');
  }

  @override
  Future<AccountModel> fetchAccount() async => _accounts.values.last;

  @override
  Future<void> revokeSession() async {}
}
