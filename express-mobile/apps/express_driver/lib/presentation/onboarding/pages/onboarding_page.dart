import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../widgets/counter_scene.dart';
import '../widgets/freedom_scene.dart';
import '../widgets/radar_scene.dart';
import '../widgets/wallet_scene.dart';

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
            title: l10n.onboardingD1Title,
            body: l10n.onboardingD1Body,
            tint: tokens.brandTint,
            sceneBuilder: (context, delta) => RadarScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingD2Title,
            body: l10n.onboardingD2Body,
            tint: tokens.accentTint,
            sceneBuilder: (context, delta) => CounterScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingD3Title,
            body: l10n.onboardingD3Body,
            tint: tokens.infoTint,
            sceneBuilder: (context, delta) => WalletScene(delta: delta),
          ),
          AppOnboardingSlide(
            title: l10n.onboardingD4Title,
            body: l10n.onboardingD4Body,
            tint: tokens.brandTint,
            sceneBuilder: (context, delta) => FreedomScene(delta: delta),
          ),
        ],
      ),
    );
  }
}
