import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/order/delivery_mode.dart';
import '../../../domain/entities/order/route_quote.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/delivery_mode_label_x.dart';

/// Bloc « prix recommandé » cliquable : un appui ouvre le choix du mode.
class OrderPriceSummary extends StatelessWidget {
  /// Crée le bloc.
  const OrderPriceSummary({
    required this.mode,
    required this.recommended,
    required this.quote,
    required this.onPressed,
    super.key,
  });

  /// Mode courant.
  final DeliveryMode mode;

  /// Prix recommandé, en FCFA.
  final int recommended;

  /// Trajet estimé.
  final RouteQuote quote;

  /// Appelé au tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final price = '${formatFcfa(recommended)} ${l10n.currencyFcfa}';
    final trip = l10n.orderTripSummary(
      quote.distanceKm.toStringAsFixed(1).replaceAll('.', ','),
      quote.durationMinutes,
    );
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: l10n.orderModeSheetTitle,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: tokens.accentTint,
          borderRadius: AppRadii.xl,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.orderRecommendedLabel(mode.label(l10n)).toUpperCase(),
                    style: context.text.caption.copyWith(
                      color: tokens.accentInk,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(price, style: context.text.heading),
                  Text(trip, style: context.text.bodySm),
                ],
              ),
            ),
            Icon(AppIcons.expand, color: tokens.accentInk),
          ],
        ),
      ),
    );
  }
}
