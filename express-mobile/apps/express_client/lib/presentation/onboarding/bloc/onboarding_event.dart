import 'package:equatable/equatable.dart';

part 'onboarding_completed.dart';
part 'onboarding_started.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => const [];
}
