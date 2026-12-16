import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../common/abidjan.dart';
import '../widgets/home_greeting.dart';
import '../widgets/home_where_card.dart';

/// Accueil du client : carte d'Abidjan avec salutation et recherche en verre flottant.
class HomePage extends StatelessWidget {
  /// Chemin de la route.
  static const path = '/home';

  /// Crée l'écran.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppSystemOverlay(
      onDark: dark,
      child: Scaffold(
        backgroundColor: context.tokens.surface100,
        body: Stack(
          children: [
            Positioned.fill(
              child: AppMap(
                center: Abidjan.center,
                zoom: Abidjan.cityZoom,
                padding: EdgeInsets.only(bottom: media.padding.bottom),
              ),
            ),
            Positioned(
              top: media.padding.top + AppSpacing.s3,
              left: AppSpacing.gutter,
              right: AppSpacing.gutter,
              child: const HomeGreeting(),
            ),
            Positioned(
              left: AppSpacing.gutter,
              right: AppSpacing.gutter,
              // `padding.bottom` inclut déjà la hauteur de la barre d'onglets flottante.
              bottom: media.padding.bottom + AppSpacing.s3,
              child: const HomeWhereCard(),
            ),
          ],
        ),
      ),
    );
  }
}
