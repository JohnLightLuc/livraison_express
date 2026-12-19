import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/history/past_ride.dart';
import 'history_status_phase.dart';

/// État de l'historique : courses chargées et pagination.
final class HistoryState extends Equatable {
  /// Crée un état.
  const HistoryState({
    this.phase = HistoryPhase.loading,
    this.rides = const [],
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failure,
  });

  /// Phase courante.
  final HistoryPhase phase;

  /// Courses chargées, de la plus récente à la plus ancienne.
  final List<PastRide> rides;

  /// Dernière page chargée (0 : aucune).
  final int page;

  /// Vrai s'il reste des pages à charger.
  final bool hasMore;

  /// Vrai pendant le chargement de la page suivante.
  final bool isLoadingMore;

  /// Vrai pendant un rafraîchissement.
  final bool isRefreshing;

  /// Échec du dernier appel.
  final Failure? failure;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  HistoryState copyWith({
    HistoryPhase? phase,
    List<PastRide>? rides,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? failure,
  }) => HistoryState(
    phase: phase ?? this.phase,
    rides: rides ?? this.rides,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    phase,
    rides,
    page,
    hasMore,
    isLoadingMore,
    isRefreshing,
    failure,
  ];
}
