import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../widgets/cash_scene.dart';
import '../widgets/order_scene.dart';
import '../widgets/price_scene.dart';
import '../widgets/track_scene.dart';

/// Introduction du premier lancement : quatre pages animées à parallaxe.
class OnboardingPage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/onboarding';

  /// Crée l'écran.
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.surface100,
      body: AppOnboardingPager(
        skipLabel: l10n.onboardingSkip,
        nextLabel: l10n.onboardingNext,
        startLabel: l10n.onboardingStart,
        onFinished: () =>
            context.read<OnboardingBloc>().add(const OnboardingCompleted()),
        slides: [
          AppOnboardingSlide(
            title: l10n.onboardingC1Title,
            body: l10n.onboardingC1Body,
            tint: tokens.brandTint,
            sceneBuilder: (context, delta) => OrderScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingC2Title,
            body: l10n.onboardingC2Body,
            tint: tokens.accentTint,
            sceneBuilder: (context, delta) => PriceScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingC3Title,
            body: l10n.onboardingC3Body,
            tint: tokens.infoTint,
            sceneBuilder: (context, delta) => TrackScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingC4Title,
            body: l10n.onboardingC4Body,
            tint: tokens.brandTint,
            sceneBuilder: (context, delta) => CashScene(delta: delta),
          ),
        ],
      ),
    );
  }
}
