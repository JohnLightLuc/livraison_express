import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../l10n/l10n_x.dart';
import '../../common/failure_message_x.dart';
import '../../history/bloc/history_bloc.dart';
import '../../history/bloc/history_event.dart';
import '../../history/bloc/history_state.dart';
import '../../history/bloc/history_status_phase.dart';
import '../../history/widgets/open_past_ride.dart';
import '../../history/widgets/past_ride_tile.dart';

/// Historique des courses, chargé page par page en descendant.
///
/// Le `BlocProvider<HistoryBloc>` est fourni par le routeur.
class OrdersPage extends HookWidget {
  /// Chemin de la route.
  static const path = '/orders';

  /// Crée l'écran.
  const OrdersPage({super.key});

  /// Distance du bas de la liste à laquelle la page suivante se charge.
  static const double _prefetchExtent = 400;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<HistoryBloc>();
    final scroll = useScrollController();
    useEffect(() {
      void onScroll() {
        if (scroll.position.extentAfter < _prefetchExtent) {
          bloc.add(const HistoryNextPageRequested());
        }
      }

      scroll.addListener(onScroll);
      return () => scroll.removeListener(onScroll);
    }, [scroll]);

    Future<void> refresh() {
      bloc.add(const HistoryRefreshed());
      return bloc.stream.firstWhere((s) => !s.isRefreshing);
    }

    return Scaffold(
      backgroundColor: context.tokens.surface100,
      body: SafeArea(
        child: BlocConsumer<HistoryBloc, HistoryState>(
          listenWhen: (p, n) => n.failure != null && p.failure != n.failure,
          listener: (context, state) {
            if (state.phase == HistoryPhase.ready) {
              showAppToast(
                context,
                state.failure!.localized(l10n),
                tone: AppToastTone.error,
              );
            }
          },
          builder: (context, state) {
            final title = Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.s5,
                AppSpacing.gutter,
                AppSpacing.s3,
              ),
              child: Text(l10n.ordersTitle, style: context.text.display),
            );
            if (state.phase == HistoryPhase.loading) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  Expanded(
                    child: Center(
                      child: AppSpinner(color: context.tokens.brand),
                    ),
                  ),
                ],
              );
            }
            final failed = state.phase == HistoryPhase.failure;
            final empty = state.rides.isEmpty;
            return RefreshIndicator(
              color: context.tokens.brand,
              onRefresh: refresh,
              child: CustomScrollView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: title),
                  if (empty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        children: [
                          Expanded(
                            child: AppEmptyState(
                              illustration: failed
                                  ? AppIllustrationKind.offline
                                  : AppIllustrationKind.orders,
                              title: failed
                                  ? state.failure!.localized(l10n)
                                  : l10n.ordersEmpty,
                              hint: failed
                                  ? l10n.historyRetryHint
                                  : l10n.ordersEmptyHint,
                            ),
                          ),
                          if (failed)
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.gutter),
                              child: AppButton(
                                label: l10n.historyRetry,
                                variant: AppButtonVariant.secondary,
                                onPressed: () =>
                                    bloc.add(const HistoryStarted()),
                              ),
                            ),
                        ],
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      sliver: SliverList.separated(
                        itemCount: state.rides.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.s3),
                        itemBuilder: (_, i) => PastRideTile(
                          ride: state.rides[i],
                          onPressed: () =>
                              openPastRide(context, state.rides[i]),
                        ),
                      ),
                    ),
                  if (state.isLoadingMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        child: Center(
                          child: AppSpinner(color: context.tokens.brand),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.s8),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
