# Express : API

Backend Laravel 13 / PostgreSQL des applications client et livreur. Règles métier : [docs/REGLES.md](../docs/REGLES.md).

## Démarrer

Prérequis : PHP 8.3+, Composer, Docker.

```sh
composer install
cp .env.example .env && php artisan key:generate
docker compose up -d --wait      # PostgreSQL sur le port 5433
php artisan migrate --seed       # --seed ajoute deux comptes de démonstration
php artisan serve                # http://localhost:8000
php artisan queue:work           # envoi des SMS de notification
php artisan schedule:work        # blocage quotidien des documents expirés
php artisan test
```

En local, les SMS (dont les codes de connexion) sont écrits dans `storage/logs/laravel.log`.
Comptes de démonstration : client `0700000001`, livreur `0700000002`.

Les photos sont acceptées jusqu'à 8 Mo : `upload_max_filesize` et `post_max_size` de PHP doivent valoir au moins `10M`.

## API (`/api/v1`)

Envoyer `Accept: application/json` et, sauf mention « public », `Authorization: Bearer <token>`.

| Méthode | Route | Corps | Rôle |
|---|---|---|---|
| POST | `/auth/otp` (public) | `phone`, `account_type` (`client`, `driver`) | Envoie le code à 4 chiffres |
| POST | `/auth/otp/verify` (public) | `phone`, `account_type`, `code`, `device_name` | Renvoie `token` et `user` |
| DELETE | `/auth/token` | | Déconnecte l'appareil |
| GET | `/me` | | Compte, statut, motif de blocage, documents |
| PUT | `/client/profile` | `last_name`, `first_name` | Active le client |
| POST | `/client/quotes` | `pickup.lat`, `pickup.lng`, `dropoff.lat`, `dropoff.lng`, `vehicle` (facultatif, moto par défaut) | Prix et fourchette de chaque mode, valables 10 minutes |
| GET | `/driver/options` (public) | | Zones, véhicules, documents demandés |
| PUT | `/driver/profile` | `last_name`, `first_name`, `zone`, `vehicle` | Étape 1 |
| POST | `/driver/documents/{type}` (multipart) | `file`, `expires_at` (permis et assurance) | Étape 2, ou renvoi d'un document refusé |
| POST | `/driver/submission` | | Envoie le dossier |

### Écran à afficher selon `status`

| `status` | Client | Livreur |
|---|---|---|
| `onboarding` | Saisie du nom | Étapes 1 et 2 |
| `pending_review` | | « Documents en cours de validation » |
| `active` | Accueil | Accueil |
| `blocked` | « Votre compte est bloqué » (voir `block`) | idem |

### Erreurs

Une erreur métier renvoie un `code` stable et un `message` en français : `otp_throttled` (avec `retry_after`), `wrong_account_type`, `account_not_active`, `account_blocked`, `profile_locked`, `document_locked`, `already_submitted`, `incomplete_application` (avec `missing`), `storage_failed`. Les erreurs de saisie suivent le format 422 de Laravel (`errors`).

## Distances, durées et communes

- `MAPS_DRIVER=estimate` (défaut) : vol d'oiseau × 1,3 à 23 km/h, sans compte ni coût.
- `MAPS_DRIVER=google` avec `GOOGLE_MAPS_KEY` : Google Routes API, avec trafic. En cas de panne, l'estimation prend le relais.
- Les contours des communes (`resources/geo/communes.json`) viennent d'OpenStreetMap, sous licence ODbL : l'application doit afficher la mention « © les contributeurs OpenStreetMap ».

## Administration, en attendant le back-office

```sh
php artisan express:review-driver KY-4408
php artisan express:block 12 fraud --note="Précision affichée à l'utilisateur"
php artisan express:unblock 12
```

## Avant la production

- Brancher un fournisseur SMS : implémenter `App\Contracts\SmsSender` et le déclarer dans `AppServiceProvider`. Le pilote `log` est refusé en production.
- Choisir la carte (`MAPS_DRIVER`).
- Renseigner les variables `SUPPORT_*` affichées aux comptes bloqués.
