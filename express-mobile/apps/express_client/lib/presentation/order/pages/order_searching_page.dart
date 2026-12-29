import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../home/pages/home_page.dart';
import '../../ride/bloc/ride_bloc.dart';
import '../../ride/bloc/ride_event.dart';
import '../../ride/bloc/ride_state.dart';
import '../../ride/bloc/ride_status.dart';
import '../../ride/pages/ride_tracking_page.dart';
import '../../ride/widgets/offer_tile.dart';
import '../bloc/order_bloc.dart';
import '../widgets/order_route_map.dart';

/// Commande envoyée : le client reçoit les offres des livreurs et en accepte une.
class OrderSearchingPage extends HookWidget {
  /// Chemin de la route.
  static const path = '/order/searching';

  /// Crée l'écran.
  const OrderSearchingPage({super.key});

  static const double _illustrationWidth = 120;
  static const double _mapBottomRatio = 0.45;
  static const double _panelMaxHeightRatio = 0.6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final order = context.read<OrderBloc>().state;
    final rideBloc = context.read<RideBloc>();
    useEffect(() {
      final placed = order.placedOrder;
      // Une course rouverte est déjà suivie par le BLoC.
      if (placed != null && rideBloc.state.orderId != placed.id) {
        rideBloc.add(
          RideStarted(
            orderId: placed.id,
            path: order.quote?.path ?? const [],
            price: placed.price,
            pickup: order.pickup,
            dropoff: order.dropoff,
          ),
        );
      }
      return null;
    }, const []);
    return BlocConsumer<RideBloc, RideState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        switch (state.status) {
          case RideStatus.tracking:
            context.go(RideTrackingPage.path);
          case RideStatus.cancelled:
            showAppToast(context, l10n.rideCancelledToast);
            context.go(HomePage.path);
          case RideStatus.failure:
            AppHaptics.error();
            if (state.failure != null) {
              showAppToast(
                context,
                state.failure!.localized(l10n),
                tone: AppToastTone.error,
              );
            }
          case RideStatus.opening ||
              RideStatus.searching ||
              RideStatus.accepting ||
              RideStatus.delivered ||
              RideStatus.finished:
            break;
        }
      },
      builder: (context, ride) {
        final price = ride.price == 0
            ? (order.placedOrder?.price ?? order.price)
            : ride.price;
        final route = l10n.orderSearchingRoute(
          ride.pickup?.name ?? '',
          ride.dropoff?.name ?? '',
        );
        return Scaffold(
          backgroundColor: context.tokens.surface100,
          body: Stack(
            children: [
              Positioned.fill(
                child: OrderRouteMap(
                  pickup: ride.pickup,
                  dropoff: ride.dropoff,
                  path: ride.path,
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
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: size.height * _panelMaxHeightRatio,
                    ),
                    child: AppGlass(
                      overMap: true,
                      borderRadius: AppRadii.sheet,
                      padding: const EdgeInsets.all(AppSpacing.s5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (ride.offers.isEmpty) ...[
                            AppFloating(
                              distance: 4,
                              child: AppIllustration(
                                kind: AppIllustrationKind.route,
                                label: l10n.orderSearchingTitle,
                                width: _illustrationWidth,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              l10n.orderSearchingTitle,
                              style: context.text.heading,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              l10n.orderSearchingBody(formatFcfa(price)),
                              style: context.text.bodyMuted,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              route,
                              style: context.text.label,
                              textAlign: TextAlign.center,
                            ),
                          ] else ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.offersTitle,
                                style: context.text.heading,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Flexible(
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: ride.offers.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.s2),
                                itemBuilder: (context, i) => OfferTile(
                                  offer: ride.offers[i],
                                  isCounter: ride.offers[i].price > price,
                                  onAccept: () => rideBloc.add(
                                    RideOfferAccepted(ride.offers[i]),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s4),
                          AppButton(
                            label: l10n.rideCancel,
                            variant: AppButtonVariant.secondary,
                            onPressed: () =>
                                rideBloc.add(const RideCancelRequested()),
                          ),
                        ],
                      ),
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
