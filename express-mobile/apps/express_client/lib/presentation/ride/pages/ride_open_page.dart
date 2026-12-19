import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../home/pages/home_page.dart';
import '../../order/pages/order_searching_page.dart';
import '../bloc/ride_bloc.dart';
import '../bloc/ride_event.dart';
import '../bloc/ride_state.dart';
import '../bloc/ride_status.dart';
import 'ride_tracking_page.dart';

/// Reprise d'une course (historique, accueil) : relecture puis écran de son étape.
class RideOpenPage extends HookWidget {
  /// Chemin de la route ; l'identifiant de la commande voyage dans `extra`.
  static const path = '/order/open';

  /// Crée l'écran.
  const RideOpenPage({required this.orderId, super.key});

  /// Commande à reprendre.
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    useEffect(() {
      context.read<RideBloc>().add(RideResumed(orderId));
      return null;
    }, [orderId]);
    return BlocListener<RideBloc, RideState>(
      listenWhen: (p, n) => p.status != n.status,
      listener: (context, state) {
        switch (state.status) {
          case RideStatus.searching:
            context.replace(OrderSearchingPage.path);
          case RideStatus.tracking || RideStatus.delivered:
            context.replace(RideTrackingPage.path);
          case RideStatus.cancelled:
            showAppToast(context, l10n.rideCancelledToast);
            context.go(HomePage.path);
          case RideStatus.failure:
            showAppToast(
              context,
              state.failure?.localized(l10n) ?? l10n.failureUnknown,
              tone: AppToastTone.error,
            );
            context.go(HomePage.path);
          case RideStatus.opening ||
              RideStatus.accepting ||
              RideStatus.finished:
            break;
        }
      },
      child: Scaffold(
        backgroundColor: context.tokens.surface100,
        body: Center(child: AppSpinner(color: context.tokens.brand)),
      ),
    );
  }
}
