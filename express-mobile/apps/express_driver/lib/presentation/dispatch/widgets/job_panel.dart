import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/job/job_stage.dart';
import '../../../l10n/l10n_x.dart';
import '../bloc/dispatch_bloc.dart';
import '../bloc/dispatch_event.dart';
import '../bloc/dispatch_state.dart';
import 'delivery_proof_sheet.dart';
import 'job_route_summary.dart';

/// Panneau de la course en cours : étape, trajet, encaissement et action suivante.
class JobPanel extends StatelessWidget {
  /// Crée le panneau.
  const JobPanel({required this.state, super.key});

  /// État courant (une course est en cours).
  final DispatchState state;

  @override
  Widget build(BuildContext context) {
    final request = state.request;
    if (request == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final toPickup = state.stage == JobStage.toPickup;
    return AppGlass(
      overMap: true,
      borderRadius: AppRadii.sheet,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            toPickup ? l10n.jobToPickupTitle : l10n.jobToDropoffTitle,
            style: context.text.heading,
          ),
          const SizedBox(height: AppSpacing.s3),
          JobRouteSummary(
            pickupName: request.pickupName,
            dropoffName: request.dropoffName,
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            l10n.jobCollectCash(formatFcfa(state.counterPrice)),
            style: context.text.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: toPickup ? l10n.jobNavigatePickup : l10n.jobNavigateDropoff,
            leading: AppIcons.navigation,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.read<DispatchBloc>().add(
              const DispatchNavigationRequested(),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: toPickup ? l10n.jobPickedUp : l10n.jobConfirmDelivery,
            isLoading: state.isAdvancing,
            onPressed: () {
              final bloc = context.read<DispatchBloc>();
              // Sans code ni photo exigés, la livraison se confirme d'un appui.
              if (toPickup || !state.needsProof) {
                bloc.add(const DispatchJobAdvanced());
                return;
              }
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => BlocProvider.value(
                  value: bloc,
                  child: DeliveryProofSheet(
                    requiresCode: state.requiresCode,
                    requiresPhoto: state.requiresPhoto,
                    onConfirm: (code) =>
                        bloc.add(DispatchJobAdvanced(code: code)),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
