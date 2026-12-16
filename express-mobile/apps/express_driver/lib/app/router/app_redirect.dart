import 'package:core/core.dart';

import '../../presentation/session/bloc/session_state.dart';
import '../../presentation/session/bloc/session_status.dart';
import 'app_routes.dart';

/// Redirection pure pilotée par la session et l'introduction ; `null` = pas de redirection.
///
/// Hors session, l'introduction passe avant tout tant qu'elle n'a pas été vue.
///
/// Ordre de priorité d'un compte connecté : bloqué, dossier à envoyer, dossier en
/// validation, actif.
String? appRedirect({
  required SessionState session,
  required Uri location,
  bool onboardingSeen = true,
}) {
  final path = location.path;
  switch (session.status) {
    case SessionStatus.unknown:
      return path == AppRoutes.splash ? null : AppRoutes.splash;
    case SessionStatus.signedOut:
      if (!onboardingSeen) {
        return path == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }
      if (path == AppRoutes.onboarding) return AppRoutes.welcome;
      return AppRoutes.isPublic(path) ? null : AppRoutes.welcome;
    case SessionStatus.signedIn:
      final account = session.account;
      if (account == null) return AppRoutes.welcome;
      if (account.status == AccountStatus.blocked) {
        return path == AppRoutes.blocked ? null : AppRoutes.blocked;
      }
      if (!account.isProfileComplete) {
        return path == AppRoutes.signup ? null : AppRoutes.signup;
      }
      if (account.status == AccountStatus.pending) {
        return path == AppRoutes.pending ? null : AppRoutes.pending;
      }
      return AppRoutes.isPrivate(path) ? null : AppRoutes.home;
  }
}
