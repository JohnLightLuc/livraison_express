import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../dispatch/bloc/dispatch_bloc.dart';
import '../../dispatch/bloc/dispatch_event.dart';
import '../../dispatch/bloc/dispatch_state.dart';
import '../../dispatch/bloc/dispatch_status.dart';
import '../../dispatch/widgets/dispatch_idle_panel.dart';
import '../../dispatch/widgets/dispatch_map.dart';
import '../../dispatch/widgets/insulated_bag_switch.dart';
import '../../dispatch/widgets/job_panel.dart';
import '../../dispatch/widgets/job_request_panel.dart';
import '../../dispatch/widgets/online_toggle.dart';
import '../../dispatch/widgets/settlement_panel.dart';
import '../widgets/home_greeting.dart';

/// Carte du livreur : disponibilité, demandes de course et course en cours.
class HomePage extends HookWidget {
  /// Chemin de la route.
  static const path = '/home';

  /// Crée l'écran.
  const HomePage({super.key});

  static const double _mapBottomRatio = 0.5;
  static const double _mapTopSpace = 90;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    // De retour au premier plan : l'écoute a pu s'arrêter pendant l'absence.
    useOnAppLifecycleStateChange((_, current) {
      if (current == AppLifecycleState.resumed) {
        context.read<DispatchBloc>().add(const DispatchStarted());
      }
    });
    return AppSystemOverlay(
      onDark: dark,
      child: BlocConsumer<DispatchBloc, DispatchState>(
        listenWhen: (p, n) =>
            p.status != n.status ||
            (n.failure != null && p.failure != n.failure),
        listener: (context, state) {
          // Un échec en course ou au décompte laisse l'écran affiché, avec le message.
          final shown =
              state.status == DispatchStatus.failure ||
              state.status == DispatchStatus.ongoing ||
              state.status == DispatchStatus.delivered;
          if (shown && state.failure != null) {
            AppHaptics.error();
            showAppToast(
              context,
              state.failure!.localized(l10n),
              tone: AppToastTone.error,
            );
          } else if (state.status == DispatchStatus.offered) {
            AppHaptics.confirm();
          }
        },
        builder: (context, state) {
          final panel = switch (state.status) {
            DispatchStatus.offered ||
            DispatchStatus.accepting => JobRequestPanel(state: state),
            DispatchStatus.ongoing => JobPanel(state: state),
            DispatchStatus.delivered => SettlementPanel(state: state),
            DispatchStatus.waiting => DispatchIdlePanel(
              illustration: AppIllustrationKind.route,
              title: l10n.dispatchWaitingTitle,
              hint: l10n.dispatchWaitingBody,
            ),
            DispatchStatus.offline ||
            DispatchStatus.failure => DispatchIdlePanel(
              illustration: AppIllustrationKind.offline,
              title: l10n.homeOfflineTitle,
              hint: l10n.homeOfflineBody,
              footer: InsulatedBagSwitch(
                value: state.hasInsulatedBag,
                onChanged: (v) => context.read<DispatchBloc>().add(
                  DispatchInsulatedBagToggled(v),
                ),
              ),
            ),
          };
          return Scaffold(
            backgroundColor: context.tokens.surface100,
            body: Stack(
              children: [
                Positioned.fill(
                  child: DispatchMap(
                    request: state.request,
                    padding: EdgeInsets.only(
                      top: media.padding.top + _mapTopSpace,
                      bottom: media.size.height * _mapBottomRatio,
                    ),
                  ),
                ),
                Positioned(
                  top: media.padding.top + AppSpacing.s3,
                  left: AppSpacing.gutter,
                  right: AppSpacing.gutter,
                  child: Row(
                    children: [
                      const Expanded(child: HomeGreeting()),
                      OnlineToggle(
                        online: state.isOnline,
                        enabled:
                            state.status != DispatchStatus.ongoing &&
                            state.status != DispatchStatus.delivered &&
                            state.status != DispatchStatus.accepting,
                        onChanged: (v) => context.read<DispatchBloc>().add(
                          DispatchOnlineToggled(v),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: AppSpacing.s3,
                  right: AppSpacing.s3,
                  bottom:
                      AppGlassNavBar.occupiedHeight(context) + AppSpacing.s3,
                  child: AnimatedSwitcher(
                    duration: context.motion(AppDurations.base),
                    switchInCurve: AppCurves.emphasized,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(state.status),
                      child: panel,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
