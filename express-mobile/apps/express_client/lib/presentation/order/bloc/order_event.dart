import 'package:equatable/equatable.dart';

import '../../../domain/entities/order/delivery_mode.dart';
import '../../../domain/entities/order/order_field.dart';
import '../../../domain/entities/order/place_suggestion.dart';

part 'order_contact_requested.dart';
part 'order_current_place_chosen.dart';
part 'order_details_submitted.dart';
part 'order_field_focused.dart';
part 'order_insulated_toggled.dart';
part 'order_mode_selected.dart';
part 'order_place_selected.dart';
part 'order_price_stepped.dart';
part 'order_query_changed.dart';
part 'order_recipient_changed.dart';
part 'order_route_submitted.dart';
part 'order_started.dart';
part 'order_submitted.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => const [];
}
