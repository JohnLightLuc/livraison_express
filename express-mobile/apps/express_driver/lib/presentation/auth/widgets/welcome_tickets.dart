import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'welcome_offer_ticket.dart';
import 'welcome_price_ticket.dart';

/// Deux tickets inclinés qui flottent doucement (illustration de la négociation).
class WelcomeTickets extends StatelessWidget {
  /// Crée les tickets.
  const WelcomeTickets({super.key});

  static const double _height = 170;
  static const double _priceAngle = -0.09;
  static const double _offerAngle = 0.07;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned(
          left: AppSpacing.s2,
          top: 0,
          child: AppFadeSlideIn(
            delay: AppDurations.slow,
            child: AppFloating(angle: _priceAngle, child: WelcomePriceTicket()),
          ),
        ),
        Positioned(
          right: 0,
          top: 74,
          child: AppFadeSlideIn(
            delay: AppDurations.slow + AppDurations.stagger * 3,
            child: const AppFloating(
              angle: _offerAngle,
              phase: 0.5,
              child: WelcomeOfferTicket(),
            ),
          ),
        ),
      ],
    ),
  );
}
