import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/dispatch_bloc.dart';
import '../bloc/dispatch_event.dart';
import '../bloc/dispatch_state.dart';
import '../bloc/dispatch_status.dart';
import 'job_route_summary.dart';
import 'request_countdown_bar.dart';

/// Panneau « Nouvelle course » : trajet, prix du client, contre-offre, réponse.
class JobRequestPanel extends StatelessWidget {
  /// Crée le panneau.
  const JobRequestPanel({required this.state, super.key});

  /// État courant (une demande est proposée).
  final DispatchState state;

  @override
  Widget build(BuildContext context) {
    final request = state.request;
    if (request == null) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = context.l10n;
    final bloc = context.read<DispatchBloc>();
    final km = request.distanceKm.toStringAsFixed(1).replaceAll('.', ',');
    final busy = state.status == DispatchStatus.accepting;
    final acceptLabel = state.isCounterOffer
        ? l10n.requestCounter(formatFcfa(state.counterPrice))
        : l10n.requestAccept(formatFcfa(state.counterPrice));
    return AppGlass(
      overMap: true,
      borderRadius: AppRadii.sheet,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RequestCountdownBar(
            key: ValueKey(request.id),
            seconds: request.expiresInSeconds,
            onExpired: () => bloc.add(const DispatchRequestExpired()),
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              Expanded(
                child: Text(l10n.requestTitle, style: context.text.heading),
              ),
              if (request.needsInsulatedBag)
                AppStatusPill(
                  label: l10n.requestInsulated,
                  tone: AppStatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          JobRouteSummary(
            pickupName: request.pickupName,
            dropoffName: request.dropoffName,
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            l10n.requestMeta(km, request.durationMinutes),
            style: context.text.bodySm,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.requestClientPrice.toUpperCase(),
            style: context.text.caption.copyWith(color: tokens.accentInk),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppPriceStepper(
            price: state.counterPrice,
            min: request.minPrice,
            max: request.maxPrice,
            currency: l10n.currencyFcfa,
            decreaseLabel: l10n.counterDecrease,
            increaseLabel: l10n.counterIncrease,
            onStep: (s) => bloc.add(DispatchCounterStepped(s)),
          ),
          Text(
            l10n.requestCounterHint(
              formatFcfa(request.minPrice),
              formatFcfa(request.maxPrice),
            ),
            style: context.text.bodySm,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: acceptLabel,
            variant: AppButtonVariant.accent,
            isLoading: busy,
            onPressed: () => bloc.add(const DispatchRequestAccepted()),
          ),
          const SizedBox(height: AppSpacing.s1),
          AppButton(
            label: l10n.requestDecline,
            variant: AppButtonVariant.ghost,
            onPressed: busy
                ? null
                : () => bloc.add(const DispatchRequestDeclined()),
          ),
        ],
      ),
    );
  }
}
