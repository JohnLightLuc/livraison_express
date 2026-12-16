import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/otp_challenge.dart';
import '../../repositories/auth_repository.dart';

/// Demande l'envoi d'un code SMS.
@injectable
class RequestOtpUseCase implements UseCase<OtpChallenge, String> {
  /// Crée le cas d'usage.
  const RequestOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<OtpChallenge>> call(String params) =>
      _repository.requestOtp(params);
}
