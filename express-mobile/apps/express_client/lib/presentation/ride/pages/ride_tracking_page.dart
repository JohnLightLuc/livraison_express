import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/ride/ride_stage.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../common/ride_stage_label_x.dart';
import '../../home/pages/home_page.dart';
import '../../order/widgets/order_route_map.dart';
import '../bloc/ride_bloc.dart';
import '../bloc/ride_event.dart';
import '../bloc/ride_state.dart';
import '../bloc/ride_status.dart';
import '../widgets/ride_driver_card.dart';
import '../widgets/ride_stage_stepper.dart';

/// Suivi de la course : livreur sur la carte, étapes, annulation avant retrait.
class RideTrackingPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/order/tracking';

  /// Crée l'écran.
  const RideTrackingPage({super.key});

  static const double _illustrationWidth = 120;
  static const double _mapBottomRatio = 0.42;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    return BlocConsumer<RideBloc, RideState>(
      listenWhen: (p, n) =>
          p.status != n.status || (n.failure != null && p.failure != n.failure),
      listener: (context, state) {
        if (state.status == RideStatus.cancelled) {
          showAppToast(context, l10n.rideCancelledToast);
          context.go(HomePage.path);
        } else if (state.status == RideStatus.finished) {
          showAppToast(context, l10n.rideRatingThanks);
          context.go(HomePage.path);
        } else if (state.failure != null) {
          AppHaptics.error();
          showAppToast(
            context,
            state.failure!.localized(l10n),
            tone: AppToastTone.error,
          );
        } else if (state.status == RideStatus.delivered) {
          AppHaptics.confirm();
        }
      },
      builder: (context, ride) {
        final stage = ride.snapshot?.stage ?? RideStage.toPickup;
        final offer = ride.acceptedOffer;
        final delivered =
            ride.status == RideStatus.delivered ||
            ride.status == RideStatus.finished;
        return Scaffold(
          backgroundColor: context.tokens.surface100,
          body: Stack(
            children: [
              Positioned.fill(
                child: OrderRouteMap(
                  pickup: ride.pickup,
                  dropoff: ride.dropoff,
                  path: ride.path.isEmpty ? const [] : ride.path,
                  driver: ride.snapshot?.driverPosition,
                  padding: EdgeInsets.only(
                    bottom: size.height * _mapBottomRatio,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s3,
                    AppSpacing.s3,
                    AppSpacing.s3,
                    AppSpacing.s3 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: AppGlass(
                    overMap: true,
                    borderRadius: AppRadii.sheet,
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (delivered) ...[
                          Center(
                            child: AppIllustration(
                              kind: AppIllustrationKind.success,
                              label: l10n.rideDeliveredTitle,
                              width: _illustrationWidth,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Text(
                            l10n.rideDeliveredTitle,
                            style: context.text.display,
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            l10n.rideDeliveredBody(formatFcfa(ride.price)),
                            style: context.text.bodyMuted,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            l10n.rideRateDriver(offer?.driverName ?? ''),
                            style: context.text.label,
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          AppRatingInput(
                            value: ride.driverRating,
                            starLabel: l10n.ratingStar,
                            onChanged: ride.isRating
                                ? null
                                : (score) => context.read<RideBloc>().add(
                                    RideDriverRated(score),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          AppButton(
                            label: l10n.rideFinish,
                            isLoading: ride.isRating,
                            onPressed: ride.driverRating == 0
                                ? null
                                : () => context.read<RideBloc>().add(
                                    const RideFinishRequested(),
                                  ),
                          ),
                        ] else ...[
                          Text(
                            stage.headline(l10n),
                            style: context.text.heading,
                          ),
                          if (ride.snapshot != null &&
                              ride.snapshot!.etaMinutes > 0)
                            Text(
                              l10n.rideEta(ride.snapshot!.etaMinutes),
                              style: context.text.bodyMuted,
                            ),
                          const SizedBox(height: AppSpacing.s4),
                          RideStageStepper(stage: stage),
                          if (offer != null) ...[
                            const SizedBox(height: AppSpacing.s4),
                            RideDriverCard(offer: offer),
                          ],
                          if (stage == RideStage.toPickup) ...[
                            const SizedBox(height: AppSpacing.s4),
                            AppButton(
                              label: l10n.rideCancel,
                              variant: AppButtonVariant.secondary,
                              onPressed: () => context.read<RideBloc>().add(
                                const RideCancelRequested(),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
