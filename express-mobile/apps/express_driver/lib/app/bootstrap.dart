import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:push/push.dart';

import '../di/injection.dart';
import '../domain/usecases/auth/verify_otp_params.dart';
import '../domain/usecases/auth/verify_otp_use_case.dart';
import '../firebase_options.dart';
import '../presentation/onboarding/bloc/onboarding_bloc.dart';
import '../presentation/onboarding/bloc/onboarding_event.dart';
import '../presentation/session/bloc/session_bloc.dart';
import '../presentation/session/bloc/session_event.dart';
import '../presentation/settings/bloc/theme_bloc.dart';
import '../presentation/settings/bloc/theme_event.dart';
import 'app.dart';

/// Démarre l'application pour l'environnement [environment] (`dev` ou `prod`).
Future<void> bootstrap({required String environment}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  await AppGlassScope.initialize();
  await initializePush(DefaultFirebaseOptions.currentPlatform);
  await configureDependencies(environment);
  // Développement : `--dart-define=MOCK_PHONE=0708091011` ouvre la session sans passer par l'OTP.
  const mockPhone = String.fromEnvironment('MOCK_PHONE');
  if (environment == 'dev' && mockPhone.isNotEmpty) {
    await getIt<VerifyOtpUseCase>()(
      const VerifyOtpParams(phone: mockPhone, code: '1234'),
    );
  }
  // L'apparence est lue avant le premier écran : pas de flash clair puis sombre.
  final theme = getIt<ThemeBloc>()..add(const ThemeStarted());
  await theme.stream.firstWhere((state) => state.loaded);
  final onboarding = getIt<OnboardingBloc>()..add(const OnboardingStarted());
  await onboarding.stream.firstWhere((state) => state.loaded);
  getIt<SessionBloc>().add(const SessionStarted());
  runApp(const App());
}
