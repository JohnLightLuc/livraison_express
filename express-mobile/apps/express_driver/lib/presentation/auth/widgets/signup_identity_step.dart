import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/application_form_error.dart';
import '../../../domain/entities/auth/driver_zone.dart';
import '../../../domain/entities/auth/vehicle_kind.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/driver_zone_label_x.dart';
import '../../common/vehicle_kind_label_x.dart';
import '../bloc/signup_bloc.dart';
import '../bloc/signup_event.dart';
import '../bloc/signup_state.dart';

/// Étape 1 : nom, prénom, zone de travail et véhicule.
class SignupIdentityStep extends StatelessWidget {
  /// Crée l'étape.
  const SignupIdentityStep({required this.state, super.key});

  /// État courant du formulaire.
  final SignupState state;

  static const double _vehicleCardWidth = 110;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SignupBloc>();
    return AppStaggerColumn(
      children: [
        Text(l10n.signupIdentityTitle, style: context.text.display),
        const SizedBox(height: AppSpacing.s3),
        Text(l10n.signupIdentitySubtitle, style: context.text.bodyMuted),
        const SizedBox(height: AppSpacing.s5),
        AppTextField(
          label: l10n.signupLastNameLabel,
          hintText: l10n.signupLastNameHint,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          errorText:
              state.errors.contains(ApplicationFormError.lastNameTooShort)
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
              state.errors.contains(ApplicationFormError.firstNameTooShort)
              ? l10n.errorNameTooShort
              : null,
          onChanged: (v) => bloc.add(SignupFirstNameChanged(v)),
        ),
        const SizedBox(height: AppSpacing.s5),
        Text(l10n.signupZoneLabel, style: context.text.label),
        const SizedBox(height: AppSpacing.s3),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final zone in DriverZone.values)
              AppChoiceChip(
                label: zone.label(l10n),
                selected: zone == state.zone,
                onPressed: () => bloc.add(SignupZoneSelected(zone)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s5),
        Text(l10n.signupVehicleLabel, style: context.text.label),
        const SizedBox(height: AppSpacing.s3),
        Row(
          children: [
            for (final vehicle in VehicleKind.offered)
              SizedBox(
                width: _vehicleCardWidth,
                child: AppChoiceCard(
                  label: vehicle.label(l10n),
                  selected: vehicle == state.vehicle,
                  onPressed: () => bloc.add(SignupVehicleSelected(vehicle)),
                  illustration: AppVehicleIllustration(
                    kind: vehicle.illustration,
                    label: vehicle.label(l10n),
                  ),
                ),
              ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Text(l10n.signupVehicleSoon, style: context.text.bodySm),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }
}
