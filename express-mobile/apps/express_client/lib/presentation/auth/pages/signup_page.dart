import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/profile_form_error.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/signup_bloc.dart';
import '../bloc/signup_event.dart';
import '../bloc/signup_state.dart';
import '../bloc/signup_status.dart';

/// Inscription : nom de famille et prénom, demandés à la première connexion seulement.
///
/// Le `BlocProvider<SignupBloc>` est fourni par le routeur. Une fois le profil
/// enregistré, la session change et le routeur ouvre l'accueil.
class SignupPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/signup';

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
            l10n.signupWelcomeToast(state.firstName.trim()),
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
        return AppScreen(
          body: SingleChildScrollView(
            child: AppStaggerColumn(
              children: [
                const SizedBox(height: AppSpacing.s4),
                Text(
                  l10n.signupEyebrow.toUpperCase(),
                  style: context.text.caption.copyWith(
                    color: context.tokens.priceInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.signupTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s3),
                Text(l10n.signupSubtitle, style: context.text.bodyMuted),
                const SizedBox(height: AppSpacing.s5),
                AppTextField(
                  label: l10n.signupLastNameLabel,
                  hintText: l10n.signupLastNameHint,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  errorText:
                      state.errors.contains(ProfileFormError.lastNameTooShort)
                      ? l10n.errorNameTooShort
                      : null,
                  onChanged: (v) => bloc.add(SignupLastNameChanged(v)),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppTextField(
                  label: l10n.signupFirstNameLabel,
                  hintText: l10n.signupFirstNameHint,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  errorText:
                      state.errors.contains(ProfileFormError.firstNameTooShort)
                      ? l10n.errorNameTooShort
                      : null,
                  onChanged: (v) => bloc.add(SignupFirstNameChanged(v)),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(l10n.signupTerms, style: context.text.bodySm),
              ],
            ),
          ),
          footer: AppButton(
            label: l10n.signupContinue,
            isLoading: state.isBusy,
            onPressed: () => bloc.add(const SignupSubmitted()),
          ),
        );
      },
    );
  }
}
