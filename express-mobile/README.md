# Express mobile

Monorepo Melos (pub workspace) des deux applications Express (livraison à prix négocié, Côte d'Ivoire, espèces uniquement).

| Dossier | Rôle |
|---|---|
| `apps/express_client` | App client : commander et négocier une course |
| `apps/express_driver` | App livreur : s'inscrire, être validé, recevoir des courses |
| `packages/core` | `Result`, `Failure`, `UseCase`, statuts de compte, utilitaires (téléphone, FCFA) |
| `packages/design_system` | Tokens (clair/sombre), thème, animations, atoms/molecules/organisms |

Les apps parlent à l'API Express quand `API_BASE_URL` est défini (`Api*DataSource`), sinon elles utilisent les
sources simulées (`Mock*DataSource`). Le choix se fait dans `di/api_data_module.dart`.
Les règles d'architecture (Bloc, une déclaration par fichier, pas de texte en dur…) sont dans [CLAUDE.md](CLAUDE.md)
et vérifiées par `tool/arch_check.dart`.

## Démarrer

```
dart pub get
melos run gen        # injectable + l10n
melos run gate       # gen + format + analyze + arch + test
melos run run:client # ou run:driver
```

## Configuration

Les clés sont passées avec `--dart-define-from-file`. Les fichiers `env/secrets*.json` ne sont pas versionnés :
copier `env/secrets.example.json` en `env/secrets.json` et renseigner les valeurs.

| Fichier | Contenu |
|---|---|
| `env/secrets.json` | API de production (`https://api-express.ochantier.ci/api/v1/`) et `GOOGLE_MAPS_API_KEY` |
| `env/secrets.local.json` | API locale (`http://10.0.2.2:8000/api/v1/` depuis l'émulateur Android) et Reverb |

## Construire les APK

Depuis `express-mobile/`, avec `env/secrets.json` en place :

```
melos run build:apk      # les deux apps
melos run build:client   # app client seule
melos run build:driver   # app livreur seule
```

Ou directement avec Flutter :

```
cd apps/express_client
flutter build apk --release -t lib/main_prod.dart --dart-define-from-file=../../env/secrets.json

cd apps/express_driver
flutter build apk --release -t lib/main_prod.dart --dart-define-from-file=../../env/secrets.json
```

Les APK sont produits dans `apps/<app>/build/app/outputs/flutter-apk/app-release.apk`.

- Un APK par architecture (fichiers plus légers) : ajouter `--split-per-abi`.
- Pour le Play Store, produire un bundle : `flutter build appbundle --release` avec les mêmes options
  (sortie dans `build/app/outputs/bundle/release/app-release.aab`).
- Installer sur un appareil branché : `flutter install --release` depuis le dossier de l'app,
  ou `adb install -r build/app/outputs/flutter-apk/app-release.apk`.

> **Signature** : la configuration `release` signe encore avec la clé de debug
> (`android/app/build.gradle.kts`). C'est suffisant pour tester, mais une clé de signature dédiée
> est obligatoire avant toute publication sur le Play Store.

## Numéros de test (mocks)

Valables seulement sans `API_BASE_URL` (sources simulées). Avec l'API, le code SMS est envoyé par le serveur.


Code SMS : `0000` refusé, tout autre code à 4 chiffres accepté.

| Fin du numéro | Client | Livreur |
|---|---|---|
| `11` | compte existant | livreur actif |
| `77` | – | dossier en validation |
| `66` | – | document refusé, à renvoyer |
| `00` | compte bloqué | compte bloqué |
| `13` | trop de demandes | trop de demandes |
| autre | nouveau client (inscription : nom, prénom) | nouveau livreur (inscription : infos puis documents → page « en validation ») |

La page « en validation » se rafraîchit seule (notification, tirer pour actualiser ou bouton **Vérifier mon dossier**).

## Modules livrés

- Splash, accueil, téléphone, code SMS, inscription, compte bloqué (client et livreur)
- Livreur : inscription en 2 étapes (zone, véhicule, 5 documents), page d'attente persistante
- Coque de navigation à onglets (client : 3, livreur : 4), pages de contenu en état vide

Tests : core 5, design_system 12, client 27, livreur 37.

## Prochains modules

Commande de course (destination, mode de livraison, sac isotherme, destinataire par numéro, prix négocié), offres et suivi côté client ;
demandes, contre-offre, crédit et recharge côté livreur ; notifications.
