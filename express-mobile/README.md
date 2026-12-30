# Express mobile

Monorepo Melos (pub workspace) des deux applications Express (livraison à prix négocié, Côte d'Ivoire, espèces uniquement).

| Dossier | Rôle |
|---|---|
| `apps/express_client` | App client : commander et négocier une course |
| `apps/express_driver` | App livreur : s'inscrire, être validé, recevoir des courses |
| `packages/core` | `Result`, `Failure`, `UseCase`, statuts de compte, utilitaires (téléphone, FCFA) |
| `packages/design_system` | Tokens (clair/sombre), thème, animations, atoms/molecules/organisms |

Le backend n'est pas opérationnel : **toutes les sources de données sont simulées** (`Mock*DataSource`).
Brancher l'API réelle = ajouter une `Remote*DataSource`, sans toucher au domain ni à la présentation.
Les règles d'architecture (Bloc, une déclaration par fichier, pas de texte en dur…) sont dans [CLAUDE.md](CLAUDE.md)
et vérifiées par `tool/arch_check.dart`.

## Démarrer

```
dart pub get
melos run gen        # injectable + l10n
melos run gate       # gen + format + analyze + arch + test
melos run run:client # ou run:driver
```

## Numéros de test (mocks)

Code SMS : `0000` refusé, tout autre code à 4 chiffres accepté.

| Fin du numéro | Client | Livreur |
|---|---|---|
| `11` | compte existant | livreur actif |
| `77` | – | dossier en validation |
| `66` | – | document refusé, à renvoyer |
| `00` | compte bloqué | compte bloqué |
| `13` | trop de demandes | trop de demandes |
| autre | nouveau client (inscription : nom, prénom) | nouveau livreur (inscription : infos puis documents → page « en validation ») |

En debug, la page « en validation » propose un bouton **Simuler la validation** qui active le compte.

## Modules livrés

- Splash, accueil, téléphone, code SMS, inscription, compte bloqué (client et livreur)
- Livreur : inscription en 2 étapes (zone, véhicule, 5 documents), page d'attente persistante
- Coque de navigation à onglets (client : 3, livreur : 4), pages de contenu en état vide

Tests : core 5, design_system 12, client 27, livreur 37.

## Prochains modules

Commande de course (destination, mode de livraison, sac isotherme, destinataire par numéro, prix négocié), offres et suivi côté client ;
demandes, contre-offre, crédit et recharge côté livreur ; notifications.
