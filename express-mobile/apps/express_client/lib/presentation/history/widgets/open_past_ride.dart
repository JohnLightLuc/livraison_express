import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/history/history_status.dart';
import '../../../domain/entities/history/past_ride.dart';
import '../../ride/pages/ride_open_page.dart';
import 'show_past_ride_sheet.dart';

/// Ouvre une course de l'historique : suivi si elle est en cours, détail sinon.
void openPastRide(BuildContext context, PastRide ride) {
  if (ride.status case HistoryStatus.searching || HistoryStatus.ongoing) {
    unawaited(context.push(RideOpenPage.path, extra: ride.id));
    return;
  }
  unawaited(showPastRideSheet(context, ride));
}
