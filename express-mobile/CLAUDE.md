# Express mobile : conventions d'équipe

Monorepo Melos (pub workspace) : `apps/express_client`, `apps/express_driver`, `packages/{core,design_system}`.
Le backend n'est pas opérationnel : **toutes les sources de données sont simulées** (`Mock*DataSource` dans `data/datasources/`).
Chaque datasource a une interface ; brancher l'API réelle = ajouter une implémentation `Remote*DataSource`, sans toucher
au domain ni à la présentation.

Ces règles reprennent celles d'O'Chantier.

## Règles non négociables

1. **Bloc uniquement. Jamais de `Cubit`, jamais de `ChangeNotifier`/ViewModel.**
2. **Pas de notion de View.** `XPage` (`StatelessWidget` ou `HookWidget`) compose directement des widgets extraits.
   Les `BlocProvider` sont dans le routeur (`app/router/`).
3. **Une seule déclaration de premier niveau par fichier** : classe, enum, mixin, extension, typedef, fonction, constante.
   - Pas de widget privé `_Xxx` : un widget public dans son fichier.
   - `part of` interdit, sauf sous-classes d'une `sealed class` (events, `Result`, `Failure`), un fichier par sous-classe.
   - Nom du fichier = nom de la déclaration en snake_case.
4. **Pas de `Widget _buildXxx()`.** On extrait un widget.
5. **Pas de `StatefulWidget`.** L'état métier vit dans un Bloc. Pour le cycle de vie UI (`TextEditingController`,
   `FocusNode`, `AnimationController`, `ScrollController`) : **`HookWidget` (`flutter_hooks`)**.
6. **Aucune valeur brute de design dans `apps/`** : pas de `Color(0x…)`, `Colors.*`, `fontSize:`, `Duration(...)` d'animation,
   `BorderRadius` numérique. Tout vient de `design_system` (tokens + `ThemeExtension`).
7. **Aucun texte utilisateur en dur** : tout passe par l'i18n (ARB, français d'abord).
8. **Couches** : `domain` → rien (ni Flutter, ni dio). `data` → domain/core. `presentation` → domain/design_system,
   **jamais data**. Le Bloc ne reçoit que des use cases. Pas de `BuildContext` dans un Bloc. `getIt` seulement dans `di/` et `app/`.
9. **Exception → `Failure` uniquement dans `RepositoryImpl`**. L'UI affiche un message localisé dérivé du type de `Failure`.
10. **Un widget utilisé dans ≥ 2 apps ou ≥ 3 écrans va dans `design_system`** (atoms → molecules → organisms).
11. **Tests** : tout Bloc a un `blocTest`, tout use case et repository un test unitaire, tout composant du design system un widget test.
12. **Navigation sans chaînes magiques** : chaque page déclare `static const path = '...'` et ses helpers de route.
    Interdit : `context.go('/login')`. Utiliser `context.go(PhonePage.path)`.
13. **Codes du contrat API → enums**, jamais de chaînes en dur (`fromCode` renvoie `null` pour un code inconnu).
14. **Animations** : durées et courbes viennent de `AppDurations` / `AppCurves`. Les transitions de page passent par
    `AppPageTransitions`. Toute animation respecte `MediaQuery.disableAnimations`.

## Structure d'une app (`lib/`)

```
app/            app.dart, bootstrap.dart, router/
di/             injection.dart, get_it_instance.dart
domain/         entities/<feature>/ repositories/ usecases/<feature>/ value_objects/
data/           datasources/<feature>/ models/<feature>/ mappers/ repositories/
presentation/<feature>/  bloc/  pages/  widgets/
l10n/           app_fr.arb, l10n_x.dart
```

Bloc : `xxx_bloc.dart`, `xxx_event.dart` (sealed) + un fichier `part` par event, `xxx_state.dart`, `xxx_status.dart`.

## Commandes

```
dart pub get              # résout tout le workspace
melos run gen             # build_runner (injectable) + gen-l10n
melos run analyze         # dart analyze --fatal-infos
melos run arch            # garde d'architecture
melos run test
melos run gate            # tout ce qui précède, avant chaque PR
melos run run:client      # lance l'app client (mocks)
melos run run:driver      # lance l'app livreur (mocks)
```

## Références

Règles métier : `../REGLES.md`. Maquettes : voir `../README.md`.
