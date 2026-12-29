import 'package:equatable/equatable.dart';

import '../../../domain/entities/order/geo_point.dart';
import '../../../domain/entities/order/place.dart';
import '../../../domain/entities/ride/driver_offer.dart';

part 'ride_cancel_requested.dart';
part 'ride_driver_rated.dart';
part 'ride_finish_requested.dart';
part 'ride_offer_accepted.dart';
part 'ride_resumed.dart';
part 'ride_started.dart';

sealed class RideEvent extends Equatable {
  const RideEvent();

  @override
  List<Object?> get props => const [];
}
