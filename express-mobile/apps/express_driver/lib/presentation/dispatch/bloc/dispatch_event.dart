import 'package:equatable/equatable.dart';

part 'dispatch_client_rated.dart';
part 'dispatch_counter_stepped.dart';
part 'dispatch_insulated_bag_toggled.dart';
part 'dispatch_job_advanced.dart';
part 'dispatch_job_finished.dart';
part 'dispatch_navigation_requested.dart';
part 'dispatch_online_toggled.dart';
part 'dispatch_proof_photo_requested.dart';
part 'dispatch_request_accepted.dart';
part 'dispatch_request_declined.dart';
part 'dispatch_request_expired.dart';
part 'dispatch_started.dart';

sealed class DispatchEvent extends Equatable {
  const DispatchEvent();

  @override
  List<Object?> get props => const [];
}
