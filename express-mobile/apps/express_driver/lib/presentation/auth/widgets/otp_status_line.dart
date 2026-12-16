import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/format_countdown.dart';
import '../bloc/otp_state.dart';

/// Ligne d'état sous les cases du code : vérification, compte à rebours ou renvoi.
class OtpStatusLine extends StatelessWidget {
  /// Crée la ligne ; [onResend] relance l'envoi quand c'est possible.
  const OtpStatusLine({required this.state, required this.onResend, super.key});

  /// État courant du code.
  final OtpState state;

  /// Demande un nouveau code.
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final Widget child;
    if (state.isBusy) {
      child = Row(
        key: const ValueKey('verifying'),
        children: [
          AppSpinner(color: tokens.brand, size: 20),
          const SizedBox(width: AppSpacing.s3),
          Text(l10n.otpVerifying, style: context.text.bodyMuted),
        ],
      );
    } else if (state.canResend) {
      child = AppButton(
        key: const ValueKey('resend'),
        label: l10n.otpResend,
        variant: AppButtonVariant.secondary,
        expanded: false,
        onPressed: onResend,
      );
    } else {
      child = Text(
        l10n.otpResendIn(formatCountdown(state.secondsLeft)),
        key: const ValueKey('countdown'),
        style: context.text.bodyMuted,
      );
    }
    return AnimatedSwitcher(
      duration: context.motion(AppDurations.base),
      switchInCurve: AppCurves.emphasized,
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(a),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
