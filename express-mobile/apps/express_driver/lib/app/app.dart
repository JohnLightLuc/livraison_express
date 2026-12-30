import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../di/injection.dart';
import '../l10n/generated/app_localizations.dart';
import '../presentation/common/theme_preference_x.dart';
import '../presentation/onboarding/bloc/onboarding_bloc.dart';
import '../presentation/session/bloc/session_bloc.dart';
import '../presentation/settings/bloc/theme_bloc.dart';
import '../presentation/settings/bloc/theme_state.dart';
import '../presentation/support/bloc/support_bloc.dart';
import '../presentation/support/bloc/support_event.dart';
import 'router/app_router.dart';

/// Racine de l'application : thème Express (clair/sombre), i18n et routeur.
class App extends HookWidget {
  /// Crée l'application.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionBloc>();
    final router = useMemoized(
      () => createAppRouter(session, getIt<OnboardingBloc>()),
      [session],
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<SessionBloc>.value(value: session),
        BlocProvider<ThemeBloc>.value(value: getIt<ThemeBloc>()),
        BlocProvider<OnboardingBloc>.value(value: getIt<OnboardingBloc>()),
        BlocProvider<SupportBloc>(
          create: (_) => getIt<SupportBloc>()..add(const SupportStarted()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        buildWhen: (p, n) => p.preference != n.preference,
        builder: (context, theme) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          themeMode: theme.preference.mode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppGlassScope(child: child!),
          routerConfig: router,
        ),
      ),
    );
  }
}
