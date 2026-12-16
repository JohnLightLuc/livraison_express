import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/signup_bloc.dart';
import '../bloc/signup_event.dart';
import '../bloc/signup_state.dart';
import '../bloc/signup_status.dart';
import '../bloc/signup_step.dart';
import '../widgets/signup_documents_step.dart';
import '../widgets/signup_identity_step.dart';

/// Inscription du livreur en 2 étapes : informations, puis documents.
///
/// Le `BlocProvider<SignupBloc>` est fourni par le routeur. Une fois le dossier
/// envoyé, la session change et le routeur ouvre la page « en validation ».
class SignupPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/signup';

  /// Nombre d'étapes du formulaire.
  static const int stepCount = 2;

  /// Crée l'écran.
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<SignupBloc, SignupState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == SignupStatus.saved) {
          showAppToast(
            context,
            l10n.signupSubmittedToast(state.firstName.trim()),
            tone: AppToastTone.success,
          );
        } else if (state.status == SignupStatus.failure &&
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
        final bloc = context.read<SignupBloc>();
        final isIdentity = state.step == SignupStep.identity;
        final stepNumber = isIdentity ? 1 : 2;
        return AppScreen(
          leading: isIdentity
              ? null
              : AppBackButton(
                  semanticLabel: l10n.back,
                  onPressed: () => bloc.add(const SignupBackRequested()),
                ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.s3),
                AppStepProgress(current: stepNumber, total: stepCount),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  l10n.signupStepCounter(stepNumber, stepCount).toUpperCase(),
                  style: context.text.caption.copyWith(
                    color: context.tokens.priceInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                AnimatedSwitcher(
                  duration: context.motion(AppDurations.base),
                  switchInCurve: AppCurves.emphasized,
                  child: isIdentity
                      ? SignupIdentityStep(
                          key: const ValueKey(SignupStep.identity),
                          state: state,
                        )
                      : SignupDocumentsStep(
                          key: const ValueKey(SignupStep.documents),
                          state: state,
                        ),
                ),
              ],
            ),
          ),
          footer: AppButton(
            label: isIdentity ? l10n.signupNext : l10n.signupSubmit,
            isLoading: state.isBusy,
            onPressed: () => bloc.add(
              isIdentity
                  ? const SignupNextRequested()
                  : const SignupSubmitted(),
            ),
          ),
        );
      },
    );
  }
}
