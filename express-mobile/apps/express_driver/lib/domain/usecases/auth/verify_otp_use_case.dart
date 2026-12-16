import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';
import 'verify_otp_params.dart';

/// Vérifie le code reçu par SMS et ouvre la session.
@injectable
class VerifyOtpUseCase implements UseCase<Account, VerifyOtpParams> {
  /// Crée le cas d'usage.
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(VerifyOtpParams params) =>
      _repository.verifyOtp(phone: params.phone, code: params.code);
}
