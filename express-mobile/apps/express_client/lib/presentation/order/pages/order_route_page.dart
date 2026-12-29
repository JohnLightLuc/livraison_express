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
import '../widgets/order_current_place_tile.dart';
import '../widgets/order_place_tile.dart';
import '../widgets/order_route_map.dart';
import 'order_details_page.dart';

/// Étape 1 : départ (position actuelle par défaut) et destination.
///
/// Une feuille qui se tire vers le haut porte les deux champs d'adresse et la
/// liste des lieux ; toucher un champ la déploie en grand pour chercher.
/// Le `BlocProvider<OrderBloc>` est fourni par le routeur pour tout le parcours.
class OrderRoutePage extends HookWidget {
  /// Chemin de la route.
  static const path = '/order/route';

  /// Crée l'écran.
  const OrderRoutePage({super.key});

  static const double _collapsed = 0.3;
  static const double _resting = 0.46;
  static const double _expanded = 0.94;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderBloc>();
    final pickupCtl = useTextEditingController();
    final dropoffCtl = useTextEditingController();
    final sheet = useMemoized(DraggableScrollableController.new);
    useEffect(() => sheet.dispose, [sheet]);
    final size = MediaQuery.sizeOf(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;

    void openSheet() {
      if (!sheet.isAttached) return;
      sheet.animateTo(
        _expanded,
        duration: AppDurations.base,
        curve: AppCurves.emphasized,
      );
    }

    void restSheet() {
      FocusManager.instance.primaryFocus?.unfocus();
      if (!sheet.isAttached) return;
      sheet.animateTo(
        _resting,
        duration: AppDurations.base,
        curve: AppCurves.emphasized,
      );
    }

    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (p, n) =>
          p.status != n.status ||
          p.pickup != n.pickup ||
          p.dropoff != n.dropoff,
      listener: (context, state) {
        final pickup = state.pickup;
        if (pickup == null) {
          if (!state.pickupIsCurrent &&
              pickupCtl.text == l10n.orderMyPosition) {
            pickupCtl.clear();
          }
        } else {
          final label = pickup.name.isEmpty
              ? l10n.orderMyPosition
              : pickup.name;
          if (pickupCtl.text != label) pickupCtl.text = label;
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
        final ready = state.pickup != null && state.dropoff != null;
        final query =
            (state.activeField == OrderField.pickup
                    ? pickupCtl.text
                    : dropoffCtl.text)
                .trim();
        // « Ma position » reste proposée au retrait, même déjà choisie.
        final showCurrent =
            state.activeField == OrderField.pickup &&
            (state.currentPlace != null || state.isLocating);
        final locatingPickup = state.isLocating && state.pickup == null;
        return Scaffold(
          backgroundColor: context.tokens.surface100,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(
                child: OrderRouteMap(
                  pickup: state.pickup,
                  dropoff: state.dropoff,
                  padding: EdgeInsets.only(bottom: size.height * _resting),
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
              DraggableScrollableSheet(
                controller: sheet,
                initialChildSize: _resting,
                minChildSize: _collapsed,
                maxChildSize: _expanded,
                snap: true,
                snapSizes: const [_resting],
                builder: (context, scroll) => AppSheetSurface(
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          controller: scroll,
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.gutter,
                            AppSpacing.s4,
                            AppSpacing.gutter,
                            AppSpacing.s4,
                          ),
                          children: [
                            Text(
                              l10n.orderRouteTitle,
                              style: context.text.heading,
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            AppMenuGroup(
                              children: [
                                AppAddressField(
                                  controller: pickupCtl,
                                  icon: state.pickupIsCurrent
                                      ? AppIcons.locate
                                      : AppIcons.circle,
                                  iconColor: context.tokens.brand,
                                  isLoading: locatingPickup,
                                  hintText: locatingPickup
                                      ? l10n.orderLocating
                                      : l10n.orderPickupHint,
                                  clearLabel: l10n.orderClearField,
                                  onFocused: () {
                                    bloc.add(
                                      const OrderFieldFocused(
                                        OrderField.pickup,
                                      ),
                                    );
                                    openSheet();
                                  },
                                  onChanged: (v) => bloc.add(
                                    OrderQueryChanged(
                                      field: OrderField.pickup,
                                      text: v,
                                    ),
                                  ),
                                ),
                                AppAddressField(
                                  controller: dropoffCtl,
                                  icon: AppIcons.flag,
                                  iconColor: context.tokens.accentInk,
                                  hintText: l10n.orderDropoffHint,
                                  clearLabel: l10n.orderClearField,
                                  onFocused: () {
                                    bloc.add(
                                      const OrderFieldFocused(
                                        OrderField.dropoff,
                                      ),
                                    );
                                    openSheet();
                                  },
                                  onChanged: (v) => bloc.add(
                                    OrderQueryChanged(
                                      field: OrderField.dropoff,
                                      text: v,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (error != null) ...[
                              const SizedBox(height: AppSpacing.s2),
                              Text(
                                error,
                                style: context.text.bodySm.copyWith(
                                  color: context.tokens.danger,
                                ),
                              ),
                            ],
                            if (state.isSearching)
                              const Padding(
                                padding: EdgeInsets.only(top: AppSpacing.s3),
                                child: LinearProgressIndicator(minHeight: 2),
                              ),
                            const SizedBox(height: AppSpacing.s3),
                            if (showCurrent)
                              OrderCurrentPlaceTile(
                                address: state.currentPlace?.name ?? '',
                                isLoading: state.currentPlace == null,
                                selected: state.pickupIsCurrent,
                                onPressed: () {
                                  bloc.add(const OrderCurrentPlaceChosen());
                                  restSheet();
                                },
                              ),
                            if (state.suggestions.isEmpty &&
                                query.length >= 3 &&
                                !state.isSearching)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s4,
                                ),
                                child: Text(
                                  l10n.orderNoResults,
                                  style: context.text.bodyMuted,
                                ),
                              ),
                            for (final place in state.suggestions)
                              OrderPlaceTile(
                                place: place,
                                onPressed: () {
                                  bloc.add(OrderPlaceSelected(place));
                                  restSheet();
                                },
                              ),
                            SizedBox(height: insets + safeBottom),
                          ],
                        ),
                      ),
                      if (ready && insets == 0)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.gutter,
                            AppSpacing.s2,
                            AppSpacing.gutter,
                            AppSpacing.s3 + safeBottom,
                          ),
                          child: AppButton(
                            label: l10n.orderContinue,
                            isLoading: state.status == OrderStatus.quoting,
                            onPressed: () =>
                                bloc.add(const OrderRouteSubmitted()),
                          ),
                        ),
                    ],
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
