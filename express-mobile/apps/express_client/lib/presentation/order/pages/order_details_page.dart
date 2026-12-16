import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/order/order_form_error.dart';
import '../../../l10n/l10n_x.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../bloc/order_status.dart';
import '../widgets/order_map_preview.dart';
import '../widgets/order_mode_row.dart';
import 'order_price_page.dart';

/// Étape 2 : mode de livraison, sac isotherme et numéro du destinataire.
class OrderDetailsPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/order/details';

  /// Crée l'écran.
  const OrderDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderBloc>();
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        if (state.status == OrderStatus.detailsConfirmed) {
          context.push(OrderPricePage.path);
        }
      },
      builder: (context, state) => AppScreen(
        leading: AppBackButton(
          semanticLabel: l10n.back,
          onPressed: () => context.pop(),
        ),
        body: SingleChildScrollView(
          child: AppStaggerColumn(
            children: [
              OrderMapPreview(state: state),
              const SizedBox(height: AppSpacing.s4),
              Text(l10n.orderDetailsTitle, style: context.text.display),
              const SizedBox(height: AppSpacing.s5),
              Text(l10n.orderModeLabel, style: context.text.label),
              const SizedBox(height: AppSpacing.s3),
              OrderModeRow(
                selected: state.mode,
                onSelected: (m) => bloc.add(OrderModeSelected(m)),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppCheckTile(
                label: l10n.orderInsulatedLabel,
                hint: l10n.orderInsulatedHint,
                checked: state.needsInsulatedBag,
                onChanged: (v) => bloc.add(OrderInsulatedToggled(v)),
              ),
              const SizedBox(height: AppSpacing.s5),
              AppTextField(
                label: l10n.orderRecipientLabel,
                hintText: l10n.orderRecipientHint,
                keyboardType: TextInputType.phone,
                errorText:
                    state.errors.contains(OrderFormError.recipientInvalid)
                    ? l10n.orderErrorRecipient
                    : null,
                onChanged: (v) => bloc.add(OrderRecipientChanged(v)),
              ),
            ],
          ),
        ),
        footer: AppButton(
          label: l10n.orderSeePrice,
          onPressed: () => bloc.add(const OrderDetailsSubmitted()),
        ),
      ),
    );
  }
}
