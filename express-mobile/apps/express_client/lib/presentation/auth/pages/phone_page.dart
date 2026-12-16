import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/otp_args.dart';
import '../bloc/phone_bloc.dart';
import '../bloc/phone_event.dart';
import '../bloc/phone_state.dart';
import '../bloc/phone_status.dart';
import 'otp_page.dart';

/// Saisie du numéro de téléphone au clavier du téléphone (étape 1 de la connexion).
///
/// Le `BlocProvider<PhoneBloc>` est fourni par le routeur.
class PhonePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/phone';

  /// Crée l'écran.
  const PhonePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PhoneBloc, PhoneState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == PhoneStatus.sent && state.challenge != null) {
          context.push(
            OtpPage.path,
            extra: OtpArgs(
              phone: state.phone,
              resendSeconds: state.challenge!.resendAfterSeconds,
            ),
          );
        } else if (state.status == PhoneStatus.failure &&
            state.failure != null) {
          AppHaptics.error();
          showAppToast(
            context,
            state.failure!.localized(l10n),
            tone: AppToastTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<PhoneBloc>();
        return AppScreen(
          leading: AppBackButton(
            semanticLabel: l10n.back,
            onPressed: () => context.pop(),
          ),
          body: SingleChildScrollView(
            child: AppStaggerColumn(
              children: [
                Text(l10n.phoneTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.phoneSubtitle, style: context.text.bodyMuted),
                const SizedBox(height: AppSpacing.s6),
                AppPhoneField(
                  value: state.phone,
                  placeholder: l10n.phonePlaceholder,
                  enabled: !state.isBusy,
                  onChanged: (v) => bloc.add(PhoneChanged(v)),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(l10n.phoneDebugHint, style: context.text.bodySm),
                ],
              ],
            ),
          ),
          footer: AppButton(
            label: l10n.phoneContinue,
            isLoading: state.isBusy,
            onPressed: state.canSubmit
                ? () => bloc.add(const PhoneSubmitted())
                : null,
          ),
        );
      },
    );
  }
}
