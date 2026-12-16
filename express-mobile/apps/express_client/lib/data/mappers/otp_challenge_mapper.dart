import '../../domain/entities/auth/otp_challenge.dart';
import '../models/auth/otp_challenge_model.dart';

/// Convertit [OtpChallengeModel] en [OtpChallenge].
abstract final class OtpChallengeMapper {
  /// Entité métier.
  static OtpChallenge toEntity(OtpChallengeModel model) =>
      OtpChallenge(phone: model.phone, resendAfterSeconds: model.resendAfter);
}
