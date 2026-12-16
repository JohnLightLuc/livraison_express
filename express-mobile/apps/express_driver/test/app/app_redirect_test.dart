import 'package:core/core.dart';
import 'package:express_driver/app/router/app_redirect.dart';
import 'package:express_driver/app/router/app_routes.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/presentation/session/bloc/session_state.dart';
import 'package:express_driver/presentation/session/bloc/session_status.dart';
import 'package:flutter_test/flutter_test.dart';

String? redirect(SessionState session, String path) =>
    appRedirect(session: session, location: Uri.parse(path));

const active = Account(
  id: 'a',
  phone: '0708091011',
  status: AccountStatus.active,
  firstName: 'Awa',
  lastName: 'Diabaté',
);

void main() {
  test('session inconnue : tout renvoie au splash', () {
    const s = SessionState();
    expect(redirect(s, AppRoutes.home), AppRoutes.splash);
    expect(redirect(s, AppRoutes.splash), isNull);
  });

  test('déconnecté : pages publiques seulement', () {
    const s = SessionState(status: SessionStatus.signedOut);
    expect(redirect(s, AppRoutes.phone), isNull);
    expect(redirect(s, AppRoutes.welcome), isNull);
    expect(redirect(s, AppRoutes.home), AppRoutes.welcome);
    expect(redirect(s, AppRoutes.splash), AppRoutes.welcome);
  });

  test('compte actif : accueil, jamais les pages de connexion', () {
    const s = SessionState(status: SessionStatus.signedIn, account: active);
    expect(redirect(s, AppRoutes.home), isNull);
    expect(redirect(s, AppRoutes.phone), AppRoutes.home);
    expect(redirect(s, AppRoutes.splash), AppRoutes.home);
  });

  test('profil incomplet : inscription obligatoire', () {
    const incomplete = Account(
      id: 'a',
      phone: '0708091011',
      status: AccountStatus.active,
    );
    const s = SessionState(status: SessionStatus.signedIn, account: incomplete);
    expect(redirect(s, AppRoutes.home), AppRoutes.signup);
    expect(redirect(s, AppRoutes.signup), isNull);
  });

  test('compte bloqué : page de blocage, prioritaire sur tout', () {
    final blocked = active.copyWith(status: AccountStatus.blocked);
    final s = SessionState(status: SessionStatus.signedIn, account: blocked);
    expect(redirect(s, AppRoutes.home), AppRoutes.blocked);
    expect(redirect(s, AppRoutes.blocked), isNull);
  });

  test('dossier en validation : page d\'attente jusqu\'à validation', () {
    final pending = active.copyWith(status: AccountStatus.pending);
    final s = SessionState(status: SessionStatus.signedIn, account: pending);
    expect(redirect(s, AppRoutes.home), AppRoutes.pending);
    expect(redirect(s, AppRoutes.signup), AppRoutes.pending);
    expect(redirect(s, AppRoutes.pending), isNull);
  });

  test('compte validé : quitte la page d\'attente', () {
    const s = SessionState(status: SessionStatus.signedIn, account: active);
    expect(redirect(s, AppRoutes.pending), AppRoutes.home);
  });

  test('première ouverture : introduction avant tout, puis accueil', () {
    const out = SessionState(status: SessionStatus.signedOut);
    String? at(String path, {required bool seen}) => appRedirect(
      session: out,
      location: Uri.parse(path),
      onboardingSeen: seen,
    );
    expect(at(AppRoutes.welcome, seen: false), AppRoutes.onboarding);
    expect(at(AppRoutes.phone, seen: false), AppRoutes.onboarding);
    expect(at(AppRoutes.onboarding, seen: false), isNull);
    expect(at(AppRoutes.onboarding, seen: true), AppRoutes.welcome);
    expect(at(AppRoutes.welcome, seen: true), isNull);
  });
}
