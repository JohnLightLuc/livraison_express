import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/document_kind.dart';
import '../../../domain/entities/auth/driver_zone.dart';
import '../../../domain/entities/auth/photo_source.dart';
import '../../../domain/entities/auth/vehicle_kind.dart';

part 'signup_back_requested.dart';
part 'signup_document_expiry_set.dart';
part 'signup_document_removed.dart';
part 'signup_document_requested.dart';
part 'signup_first_name_changed.dart';
part 'signup_last_name_changed.dart';
part 'signup_next_requested.dart';
part 'signup_submitted.dart';
part 'signup_vehicle_selected.dart';
part 'signup_zone_selected.dart';

sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => const [];
}
