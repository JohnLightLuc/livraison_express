import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/abidjan.dart';
import '../../ride/pages/ride_open_page.dart';
import '../bloc/active_rides_bloc.dart';
import '../bloc/active_rides_state.dart';
import '../widgets/home_active_ride_card.dart';
import '../widgets/home_greeting.dart';
import '../widgets/home_where_card.dart';

/// Accueil du client : carte d'Abidjan, course en cours et recherche en verre flottant.
class HomePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/home';

  /// Crée l'écran.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppSystemOverlay(
      onDark: dark,
      child: Scaffold(
        backgroundColor: context.tokens.surface100,
        body: Stack(
          children: [
            Positioned.fill(
              child: AppMap(
                center: Abidjan.center,
                zoom: Abidjan.cityZoom,
                padding: EdgeInsets.only(
                  bottom: AppGlassNavBar.occupiedHeight(context),
                ),
              ),
            ),
            Positioned(
              top: media.padding.top + AppSpacing.s3,
              left: AppSpacing.gutter,
              right: AppSpacing.gutter,
              child: const HomeGreeting(),
            ),
            Positioned(
              left: AppSpacing.gutter,
              right: AppSpacing.gutter,
              bottom: AppGlassNavBar.occupiedHeight(context) + AppSpacing.s3,
              child: BlocBuilder<ActiveRidesBloc, ActiveRidesState>(
                builder: (context, active) {
                  final current = active.rides.firstOrNull;
                  void open() => unawaited(
                    context.push(RideOpenPage.path, extra: current!.id),
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (current != null) ...[
                        HomeActiveRideCard(ride: current, onPressed: open),
                        const SizedBox(height: AppSpacing.s3),
                      ],
                      HomeWhereCard(
                        onBlocked: active.canOrder
                            ? null
                            : () {
                                showAppToast(
                                  context,
                                  l10n.failureActiveOrderLimit,
                                );
                                if (current != null) open();
                              },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
