import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/order/order_field.dart';
import '../../../domain/entities/order/order_form_error.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../bloc/order_status.dart';
import '../widgets/order_place_tile.dart';
import '../widgets/order_route_map.dart';
import 'order_details_page.dart';

/// Étape 1 : départ et destination, sur la carte, avec lieux proposés.
///
/// Le `BlocProvider<OrderBloc>` est fourni par le routeur pour tout le parcours.
class OrderRoutePage extends HookWidget {
  /// Chemin de la route.
  static const path = '/order/route';

  /// Crée l'écran.
  const OrderRoutePage({super.key});

  static const double _panelMaxHeightRatio = 0.62;
  static const double _mapBottomRatio = 0.45;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderBloc>();
    final pickupCtl = useTextEditingController();
    final dropoffCtl = useTextEditingController();
    final size = MediaQuery.sizeOf(context);
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (p, n) =>
          p.status != n.status ||
          p.pickup != n.pickup ||
          p.dropoff != n.dropoff,
      listener: (context, state) {
        if (state.pickup != null && pickupCtl.text != state.pickup!.name) {
          pickupCtl.text = state.pickup!.name;
        }
        if (state.dropoff != null && dropoffCtl.text != state.dropoff!.name) {
          dropoffCtl.text = state.dropoff!.name;
        }
        if (state.status == OrderStatus.quoted) {
          context.push(OrderDetailsPage.path);
        } else if (state.status == OrderStatus.failure &&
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
        final error = state.errors.contains(OrderFormError.sameAddress)
            ? l10n.orderErrorSameAddress
            : state.errors.contains(OrderFormError.routeIncomplete)
            ? l10n.orderErrorRouteIncomplete
            : null;
        return Scaffold(
          backgroundColor: context.tokens.surface100,
          body: Stack(
            children: [
              Positioned.fill(
                child: OrderRouteMap(
                  pickup: state.pickup,
                  dropoff: state.dropoff,
                  padding: EdgeInsets.only(
                    bottom: size.height * _mapBottomRatio,
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + AppSpacing.s3,
                left: AppSpacing.gutter,
                child: AppBackButton(
                  semanticLabel: l10n.back,
                  onPressed: () => context.pop(),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.orderRouteTitle,
                            style: context.text.heading,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: l10n.orderPickupLabel,
                            hintText: l10n.orderPickupHint,
                            controller: pickupCtl,
                            textInputAction: TextInputAction.next,
                            onFocused: () => bloc.add(
                              OrderQueryChanged(
                                field: OrderField.pickup,
                                text: pickupCtl.text,
                              ),
                            ),
                            onChanged: (v) => bloc.add(
                              OrderQueryChanged(
                                field: OrderField.pickup,
                                text: v,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          AppTextField(
                            label: l10n.orderDropoffLabel,
                            hintText: l10n.orderDropoffHint,
                            controller: dropoffCtl,
                            errorText: error,
                            onFocused: () => bloc.add(
                              OrderQueryChanged(
                                field: OrderField.dropoff,
                                text: dropoffCtl.text,
                              ),
                            ),
                            onChanged: (v) => bloc.add(
                              OrderQueryChanged(
                                field: OrderField.dropoff,
                                text: v,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Flexible(
                            child: ListView(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              children: [
                                for (final place in state.suggestions)
                                  OrderPlaceTile(
                                    place: place,
                                    onPressed: () =>
                                        bloc.add(OrderPlaceSelected(place)),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          AppButton(
                            label: l10n.orderContinue,
                            isLoading: state.status == OrderStatus.quoting,
                            onPressed: () =>
                                bloc.add(const OrderRouteSubmitted()),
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
