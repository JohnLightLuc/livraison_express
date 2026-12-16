import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../common/mask_phone.dart';
import '../bloc/otp_bloc.dart';
import '../bloc/otp_event.dart';
import '../bloc/otp_state.dart';
import '../bloc/otp_status.dart';
import '../widgets/otp_status_line.dart';

/// Saisie du code reçu par SMS (étape 2 de la connexion).
///
/// Le `BlocProvider<OtpBloc>` est fourni par le routeur, qui lit `OtpArgs` dans `extra`.
class OtpPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/otp';

  /// Crée l'écran.
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<OtpBloc, OtpState>(
      listenWhen: (p, n) =>
          p.errorTick != n.errorTick || p.resendCount != n.resendCount,
      listener: (context, state) {
        if (state.failure != null) {
          AppHaptics.error();
          showAppToast(
            context,
            state.failure!.localized(l10n),
            tone: AppToastTone.error,
          );
        } else {
          showAppToast(context, l10n.otpResent, tone: AppToastTone.success);
        }
      },
      builder: (context, state) {
        final bloc = context.read<OtpBloc>();
        return AppScreen(
          leading: AppBackButton(
            semanticLabel: l10n.back,
            onPressed: () => context.pop(),
          ),
          body: SingleChildScrollView(
            child: AppStaggerColumn(
              children: [
                Text(l10n.otpTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  l10n.otpSubtitle(maskPhone(state.phone)),
                  style: context.text.bodyMuted,
                ),
                const SizedBox(height: AppSpacing.s6),
                AppOtpField(
                  code: state.code,
                  length: OtpState.codeLength,
                  hasError: state.status == OtpStatus.failure,
                  errorTick: state.errorTick,
                  enabled: state.status != OtpStatus.verifying,
                  onChanged: (v) => bloc.add(OtpCodeChanged(v)),
                ),
                const SizedBox(height: AppSpacing.s5),
                OtpStatusLine(
                  state: state,
                  onResend: () => bloc.add(const OtpResendRequested()),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(l10n.otpDebugHint, style: context.text.bodySm),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
