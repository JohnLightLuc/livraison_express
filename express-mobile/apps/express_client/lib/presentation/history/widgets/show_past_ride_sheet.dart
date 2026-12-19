import 'package:flutter/material.dart';

import '../../../domain/entities/history/past_ride.dart';
import 'past_ride_sheet.dart';

/// Affiche le détail de [ride] dans une feuille du bas.
Future<void> showPastRideSheet(BuildContext context, PastRide ride) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => PastRideSheet(ride: ride),
    );
