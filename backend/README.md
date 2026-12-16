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
php artisan queue:work --sleep=0.5  # indispensable : diffusion des demandes, expirations, temps réel, SMS
php artisan reverb:start         # temps réel (WebSocket, port 8085)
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
| POST | `/client/deliveries` | `quote_id`, `mode`, `price`, `pickup_address`, `dropoff_address`, `recipient_name`, `recipient_phone`, `note` (facultatif) | Propose un prix aux livreurs |
| GET | `/client/deliveries`, `/client/deliveries/{id}` | | Courses du client, avec les offres reçues |
| POST | `/client/deliveries/{id}/offers/{offer}/accept` | | Choisit un livreur |
| POST | `/client/deliveries/{id}/cancel` | `reason` (obligatoire après le choix) | Annule, jusqu'à la livraison |
| GET | `/client/deliveries/{id}/photos/{pickup ou delivery}` | | Photo du retrait ou de la remise |
| POST | `/client/deliveries/{id}/dispute` | `category`, `description` | Ouvre un litige après la livraison |
| PUT | `/driver/availability` | `online`, `lat`, `lng` | Passe en ligne ou hors ligne |
| PUT | `/driver/location` | `lat`, `lng` | À envoyer au moins une fois par minute en ligne |
| GET | `/driver/requests` | | Demandes ouvertes reçues |
| POST | `/driver/requests/{id}/offers` | `price` | Accepte (même prix) ou contre-propose |
| GET | `/driver/deliveries` | | Courses du livreur |
| POST | `/driver/deliveries/{id}/start` | | En route vers le retrait |
| POST | `/driver/deliveries/{id}/pickup` (multipart) | `photo` (facultatif) | Colis récupéré |
| POST | `/driver/deliveries/{id}/depart` | | En livraison, SMS au destinataire |
| POST | `/driver/deliveries/{id}/deliver` (multipart) | `photo`, `lat`, `lng`, `code` (si `requires_code`) | Livre, à moins de 150 m, et prélève les frais |
| POST | `/driver/deliveries/{id}/cancel` | `reason` | Annule, jusqu'à la livraison |
| POST | `/driver/deliveries/{id}/dispute` | `category`, `description` | Ouvre un litige après la livraison |
| GET | `/driver/options` (public) | | Zones, véhicules, documents demandés |
| PUT | `/driver/profile` | `last_name`, `first_name`, `zone`, `vehicle` | Étape 1 |
| POST | `/driver/documents/{type}` (multipart) | `file`, `expires_at` (permis et assurance) | Étape 2, ou renvoi d'un document refusé |
| POST | `/driver/submission` | | Envoie le dossier |

### Temps réel

Se connecter à Reverb (protocole Pusher) avec `REVERB_APP_KEY`, puis s'abonner au canal privé `private-user.{id}`. L'autorisation se demande à `POST /api/v1/broadcasting/auth` avec le jeton.

| Événement | Destinataire | Contenu | À faire |
|---|---|---|---|
| `delivery.requested` | Livreur | `id` | Recharger `GET /driver/requests` |
| `driver.moved` | Client, pendant la course | `id`, `lat`, `lng` | Déplacer le livreur sur la carte |
| `delivery.updated` | Client et livreurs concernés | `id`, `status` | Recharger la course |

Après une coupure, recharger les mêmes routes : les événements manqués ne sont pas renvoyés.

### Écran à afficher selon `status`

| `status` | Client | Livreur |
|---|---|---|
| `onboarding` | Saisie du nom | Étapes 1 et 2 |
| `pending_review` | | « Documents en cours de validation » |
| `active` | Accueil | Accueil |
| `blocked` | « Votre compte est bloqué » (voir `block`) | idem |

### Erreurs

Une erreur métier renvoie un `code` stable et un `message` en français : `otp_throttled` (avec `retry_after`), `wrong_account_type`, `account_not_active`, `account_blocked`, `profile_locked`, `document_locked`, `already_submitted`, `incomplete_application` (avec `missing`), `quote_expired`, `mode_unavailable`, `invalid_price` (avec `min`, `max`, `step`), `already_requested`, `request_closed`, `driver_unavailable`, `no_counters_left`, `offer_unavailable`, `already_cancelled`, `reason_required`, `insufficient_credit` (avec `credit`, `minimum`), `invalid_step` (avec `status` : recharger la course), `too_far` (avec `distance_m`, `maximum_m`), `wrong_code`, `code_locked`, `already_delivered`, `dispute_unavailable`, `storage_failed`. Les erreurs de saisie suivent le format 422 de Laravel (`errors`).

## Distances, durées et communes

- `MAPS_DRIVER=estimate` (défaut) : vol d'oiseau × 1,3 à 23 km/h, sans compte ni coût.
- `MAPS_DRIVER=google` avec `GOOGLE_MAPS_KEY` : Google Routes API, avec trafic. En cas de panne, l'estimation prend le relais.
- Les contours des communes (`resources/geo/communes.json`) viennent d'OpenStreetMap, sous licence ODbL : l'application doit afficher la mention « © les contributeurs OpenStreetMap ».

## Administration, en attendant le back-office

```sh
php artisan express:review-driver KY-4408
php artisan express:recharge KY-4408 5000
php artisan express:disputes
php artisan express:resolve-dispute 3 "Décision prise"
php artisan express:block 12 fraud --note="Précision affichée à l'utilisateur"
php artisan express:unblock 12
```

## Suivi du destinataire

Le destinataire reçoit par SMS un lien `APP_URL/suivi/{jeton}`, sans compte ni application. Sur un vrai téléphone, `APP_URL` doit donc être une adresse accessible.

## Avant la production

- Brancher un fournisseur SMS : implémenter `App\Contracts\SmsSender` et le déclarer dans `AppServiceProvider`. Le pilote `log` est refusé en production.
- Choisir la carte (`MAPS_DRIVER`).
- Renseigner les variables `SUPPORT_*` affichées aux comptes bloqués.
