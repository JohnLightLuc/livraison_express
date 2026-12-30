import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../di/injection.dart';
import '../../presentation/account/bloc/app_info_bloc.dart';
import '../../presentation/account/bloc/app_info_event.dart';
import '../../presentation/account/pages/about_page.dart';
import '../../presentation/account/pages/appearance_page.dart';
import '../../presentation/account/pages/help_page.dart';
import '../../presentation/account/pages/privacy_page.dart';
import '../../presentation/account/pages/profile_page.dart';
import '../../presentation/account/pages/terms_page.dart';
import '../../presentation/auth/bloc/otp_args.dart';
import '../../presentation/auth/bloc/otp_bloc.dart';
import '../../presentation/auth/bloc/otp_event.dart';
import '../../presentation/auth/bloc/pending_bloc.dart';
import '../../presentation/auth/bloc/pending_event.dart';
import '../../presentation/auth/bloc/phone_bloc.dart';
import '../../presentation/auth/bloc/replace_document_bloc.dart';
import '../../presentation/auth/bloc/signup_bloc.dart';
import '../../presentation/auth/pages/blocked_page.dart';
import '../../presentation/auth/pages/otp_page.dart';
import '../../presentation/auth/pages/pending_page.dart';
import '../../presentation/auth/pages/phone_page.dart';
import '../../presentation/auth/pages/signup_page.dart';
import '../../presentation/auth/pages/welcome_page.dart';
import '../../presentation/dispatch/bloc/dispatch_bloc.dart';
import '../../presentation/dispatch/bloc/dispatch_event.dart';
import '../../presentation/history/bloc/history_bloc.dart';
import '../../presentation/history/bloc/history_event.dart';
import '../../presentation/home/pages/account_page.dart';
import '../../presentation/home/pages/earnings_page.dart';
import '../../presentation/home/pages/home_page.dart';
import '../../presentation/home/pages/orders_page.dart';
import '../../presentation/onboarding/bloc/onboarding_bloc.dart';
import '../../presentation/onboarding/pages/onboarding_page.dart';
import '../../presentation/session/bloc/session_bloc.dart';
import '../../presentation/shell/app_shell.dart';
import '../../presentation/splash/pages/splash_page.dart';
import '../../presentation/wallet/bloc/recharge_bloc.dart';
import '../../presentation/wallet/bloc/wallet_bloc.dart';
import '../../presentation/wallet/bloc/wallet_event.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'build_app_page.dart';
import 'root_navigator_key.dart';
import 'router_refresh_stream.dart';

/// Routeur de l'app ; [sessionBloc] pilote `redirect` et `refreshListenable`.
///
/// Les quatre onglets vivent dans un `StatefulShellRoute.indexedStack` (l'état de
/// chaque branche est conservé). Les `BlocProvider` des écrans sont créés ici.
GoRouter createAppRouter(
  SessionBloc sessionBloc,
  OnboardingBloc onboardingBloc,
) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  redirect: (context, state) => appRedirect(
    session: sessionBloc.state,
    location: state.uri,
    onboardingSeen: onboardingBloc.state.seen,
  ),
  refreshListenable: RouterRefreshStream([
    sessionBloc.stream,
    onboardingBloc.stream,
  ]),
  routes: [
    GoRoute(
      path: SplashPage.path,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const SplashPage()),
    ),
    GoRoute(
      path: OnboardingPage.path,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const OnboardingPage()),
    ),
    GoRoute(
      path: WelcomePage.path,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const WelcomePage()),
    ),
    GoRoute(
      path: PhonePage.path,
      pageBuilder: (context, state) => buildAppPage(
        state: state,
        child: BlocProvider<PhoneBloc>(
          create: (_) => getIt<PhoneBloc>(),
          child: const PhonePage(),
        ),
      ),
    ),
    GoRoute(
      path: OtpPage.path,
      // Les données du flux voyagent dans `extra`, jamais dans l'URL.
      redirect: (context, state) =>
          state.extra is OtpArgs ? null : AppRoutes.phone,
      pageBuilder: (context, state) {
        final args = state.extra! as OtpArgs;
        return buildAppPage(
          state: state,
          child: BlocProvider<OtpBloc>(
            create: (_) => getIt<OtpBloc>()
              ..add(
                OtpStarted(
                  phone: args.phone,
                  resendSeconds: args.resendSeconds,
                ),
              ),
            child: const OtpPage(),
          ),
        );
      },
    ),
    GoRoute(
      path: SignupPage.path,
      pageBuilder: (context, state) => buildAppPage(
        state: state,
        child: BlocProvider<SignupBloc>(
          create: (_) => getIt<SignupBloc>(),
          child: const SignupPage(),
        ),
      ),
    ),
    GoRoute(
      path: PendingPage.path,
      pageBuilder: (context, state) => buildAppPage(
        state: state,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<PendingBloc>(
              create: (_) => getIt<PendingBloc>()..add(const PendingStarted()),
            ),
            BlocProvider<ReplaceDocumentBloc>(
              create: (_) => getIt<ReplaceDocumentBloc>(),
            ),
          ],
          child: const PendingPage(),
        ),
      ),
    ),
    GoRoute(
      path: BlockedPage.path,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const BlockedPage()),
    ),
    // Menus du compte : écrans plein écran au-dessus des onglets.
    GoRoute(
      path: ProfilePage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const ProfilePage()),
    ),
    GoRoute(
      path: AppearancePage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const AppearancePage()),
    ),
    GoRoute(
      path: HelpPage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const HelpPage()),
    ),
    GoRoute(
      path: TermsPage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const TermsPage()),
    ),
    GoRoute(
      path: PrivacyPage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) =>
          buildAppPage(state: state, child: const PrivacyPage()),
    ),
    GoRoute(
      path: AboutPage.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => buildAppPage(
        state: state,
        child: BlocProvider<AppInfoBloc>(
          create: (_) => getIt<AppInfoBloc>()..add(const AppInfoStarted()),
          child: const AboutPage(),
        ),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => MultiBlocProvider(
        providers: [
          BlocProvider<DispatchBloc>(
            create: (_) => getIt<DispatchBloc>()..add(const DispatchStarted()),
          ),
          BlocProvider<WalletBloc>.value(
            value: getIt<WalletBloc>()..add(const WalletStarted()),
          ),
        ],
        child: AppShell(navigationShell: navigationShell),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: HomePage.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: const HomePage(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: OrdersPage.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: BlocProvider<HistoryBloc>(
                  create: (_) =>
                      getIt<HistoryBloc>()..add(const HistoryStarted()),
                  child: const OrdersPage(),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: EarningsPage.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: BlocProvider<RechargeBloc>(
                  create: (_) => getIt<RechargeBloc>(),
                  child: const EarningsPage(),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AccountPage.path,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: const AccountPage(),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
