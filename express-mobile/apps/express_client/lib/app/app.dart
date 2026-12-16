import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../di/injection.dart';
import '../l10n/generated/app_localizations.dart';
import '../presentation/session/bloc/session_bloc.dart';
import 'router/app_router.dart';

/// Racine de l'application : thème Express (clair/sombre), i18n et routeur.
class App extends HookWidget {
  /// Crée l'application.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final session = getIt<SessionBloc>();
    final router = useMemoized(() => createAppRouter(session), [session]);
    return BlocProvider<SessionBloc>.value(
      value: session,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppGlassScope(child: child!),
        routerConfig: router,
      ),
    );
  }
}
