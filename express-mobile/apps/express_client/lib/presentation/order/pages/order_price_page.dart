import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/order/acceptance_chance.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../bloc/order_status.dart';
import '../widgets/order_map_preview.dart';
import '../widgets/order_mode_sheet.dart';
import '../widgets/order_price_summary.dart';
import 'order_searching_page.dart';

/// Étape 3 : prix recommandé (mode modifiable) et prix proposé par le client.
class OrderPricePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/order/price';

  /// Crée l'écran.
  const OrderPricePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderBloc>();
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == OrderStatus.placed) {
          context.go(OrderSearchingPage.path);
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
        final range = state.range;
        final quote = state.quote;
        if (range == null || quote == null) return const SizedBox.shrink();
        final chance = switch (range.chanceOf(state.price)) {
          AcceptanceChance.low => l10n.orderChanceLow,
          AcceptanceChance.good => l10n.orderChanceGood,
          AcceptanceChance.high => l10n.orderChanceHigh,
        };
        return AppScreen(
          leading: AppBackButton(
            semanticLabel: l10n.back,
            onPressed: () => context.pop(),
          ),
          body: SingleChildScrollView(
            child: AppStaggerColumn(
              children: [
                OrderMapPreview(state: state),
                const SizedBox(height: AppSpacing.s4),
                Text(l10n.orderPriceTitle, style: context.text.display),
                const SizedBox(height: AppSpacing.s5),
                OrderPriceSummary(
                  mode: state.mode,
                  recommended: range.recommended,
                  quote: quote,
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (sheetContext) => OrderModeSheet(
                      selected: state.mode,
                      modes: quote.availableModes,
                      onSelected: (m) {
                        bloc.add(OrderModeSelected(m));
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                AppPriceStepper(
                  price: state.price,
                  min: range.min,
                  max: range.max,
                  currency: l10n.currencyFcfa,
                  decreaseLabel: l10n.orderPriceDecrease,
                  increaseLabel: l10n.orderPriceIncrease,
                  onStep: (s) => bloc.add(OrderPriceStepped(s)),
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  l10n.orderRangeHint(
                    formatFcfa(range.min),
                    formatFcfa(range.max),
                  ),
                  style: context.text.bodySm,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(chance, style: context.text.bodyMuted),
              ],
            ),
          ),
          footer: AppButton(
            label: l10n.orderPropose(formatFcfa(state.price)),
            isLoading: state.status == OrderStatus.placing,
            onPressed: () => bloc.add(const OrderSubmitted()),
          ),
        );
      },
    );
  }
}
