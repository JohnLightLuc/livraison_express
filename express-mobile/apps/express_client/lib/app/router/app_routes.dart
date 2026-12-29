import '../../presentation/account/pages/about_page.dart';
import '../../presentation/account/pages/appearance_page.dart';
import '../../presentation/account/pages/help_page.dart';
import '../../presentation/account/pages/privacy_page.dart';
import '../../presentation/account/pages/profile_page.dart';
import '../../presentation/account/pages/terms_page.dart';
import '../../presentation/auth/pages/blocked_page.dart';
import '../../presentation/auth/pages/otp_page.dart';
import '../../presentation/auth/pages/phone_page.dart';
import '../../presentation/auth/pages/signup_page.dart';
import '../../presentation/auth/pages/welcome_page.dart';
import '../../presentation/home/pages/account_page.dart';
import '../../presentation/home/pages/home_page.dart';
import '../../presentation/home/pages/orders_page.dart';
import '../../presentation/onboarding/pages/onboarding_page.dart';
import '../../presentation/order/pages/order_details_page.dart';
import '../../presentation/order/pages/order_price_page.dart';
import '../../presentation/order/pages/order_route_page.dart';
import '../../presentation/order/pages/order_searching_page.dart';
import '../../presentation/ride/pages/ride_open_page.dart';
import '../../presentation/ride/pages/ride_tracking_page.dart';
import '../../presentation/splash/pages/splash_page.dart';

/// Chemins du routeur et leur visibilité.
abstract final class AppRoutes {
  /// Démarrage.
  static const splash = SplashPage.path;

  /// Introduction du premier lancement.
  static const onboarding = OnboardingPage.path;

  /// Accueil non connecté.
  static const welcome = WelcomePage.path;

  /// Saisie du numéro.
  static const phone = PhonePage.path;

  /// Saisie du code SMS.
  static const otp = OtpPage.path;

  /// Inscription (prénom et nom).
  static const signup = SignupPage.path;

  /// Compte bloqué.
  static const blocked = BlockedPage.path;

  /// Accueil connecté.
  static const home = HomePage.path;

  /// Chemins accessibles sans session.
  static const publicPaths = <String>{welcome, phone, otp};

  /// Chemins réservés à un compte actif.
  static const privatePaths = <String>{
    HomePage.path,
    OrdersPage.path,
    AccountPage.path,
    ProfilePage.path,
    AppearancePage.path,
    HelpPage.path,
    TermsPage.path,
    PrivacyPage.path,
    AboutPage.path,
    OrderRoutePage.path,
    OrderDetailsPage.path,
    OrderPricePage.path,
    OrderSearchingPage.path,
    RideTrackingPage.path,
    RideOpenPage.path,
  };

  /// Vrai si [path] est accessible sans session.
  static bool isPublic(String path) => publicPaths.contains(path);

  /// Vrai si [path] est réservé à un compte actif.
  static bool isPrivate(String path) => privatePaths.contains(path);
}
