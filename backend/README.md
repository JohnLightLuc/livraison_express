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
En local et en staging (`APP_ENV=staging`), `OTP_DEFAULT_CODE=1234` remplace le code aléatoire par un code fixe à 4 chiffres. La variable est ignorée dans les autres environnements, dont la production.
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
| GET | `/client/config` (public) | | Contacts du support, modes, pas de prix |
| GET | `/client/places` | `q`, `lat`, `lng`, `session` (tous facultatifs) | Recherche de lieux ; lieux populaires si `q` a moins de 3 lettres |
| GET | `/client/places/{id}` | `session` (facultatif) | Position du lieu choisi |
| GET | `/client/places/reverse` | `lat`, `lng` | Nom de la position actuelle |
| POST | `/client/quotes` | `pickup.lat`, `pickup.lng`, `dropoff.lat`, `dropoff.lng`, `vehicle` (facultatif, moto par défaut) | Prix et fourchette de chaque mode, valables 10 minutes, et tracé (`polyline`, format Google) |
| POST | `/client/deliveries` | `quote_id`, `mode`, `price`, `pickup_address`, `dropoff_address`, `recipient_phone`, `needs_insulated_bag`, `recipient_name` et `note` (ces trois derniers facultatifs) | Propose un prix aux livreurs |
| GET | `/client/deliveries`, `/client/deliveries/{id}` | | Courses du client, avec les offres reçues. Liste par pages de 20, filtre `state` (`ongoing`, `finished`) |
| POST | `/client/deliveries/{id}/offers/{offer}/accept` | | Choisit un livreur |
| POST | `/client/deliveries/{id}/cancel` | `reason` (obligatoire après le choix) | Annule, jusqu'à la livraison |
| GET | `/client/deliveries/{id}/photos/{pickup ou delivery}` | | Photo du retrait ou de la remise |
| POST | `/client/deliveries/{id}/dispute` | `category`, `description` | Ouvre un litige après la livraison |
| POST | `/client/deliveries/{id}/rating` | `score` (1 à 5), `comment` (facultatif) | Note le livreur, une seule fois, après la livraison |
| PUT | `/driver/availability` | `online`, `lat`, `lng`, `insulated_bag` (facultatif, mémorisé) | Passe en ligne ou hors ligne |
| PUT | `/driver/location` | `lat`, `lng` | À envoyer au moins une fois par minute en ligne |
| GET | `/driver/requests` | | Demandes ouvertes reçues |
| POST | `/driver/requests/{id}/offers` | `price` | Accepte (même prix) ou contre-propose |
| GET | `/driver/deliveries`, `/driver/deliveries/{id}` | | Courses du livreur. Liste par pages de 20, filtre `state` (`ongoing`, `finished`) |
| POST | `/driver/deliveries/{id}/start` | | En route vers le retrait |
| POST | `/driver/deliveries/{id}/pickup` (multipart) | `photo` (facultatif) | Colis récupéré |
| POST | `/driver/deliveries/{id}/depart` | | En livraison, SMS au destinataire |
| POST | `/driver/deliveries/{id}/deliver` (multipart) | `lat`, `lng`, `code` (si `requires_code`), `photo` (facultatif, sauf si `proof_photo` est activé) | Livre, à moins de 150 m, et prélève les frais |
| POST | `/driver/deliveries/{id}/cancel` | `reason` | Annule, jusqu'à la livraison |
| POST | `/driver/deliveries/{id}/dispute` | `category`, `description` | Ouvre un litige après la livraison |
| POST | `/driver/deliveries/{id}/rating` | `score` (1 à 5), `comment` (facultatif) | Note le client, une seule fois, après la livraison |
| GET | `/driver/wallet` | | Crédit, gains du jour et 8 derniers mouvements |
| GET | `/driver/wallet/transactions` | | Tous les mouvements, par pages de 20 |
| GET | `/driver/config` (public) | | Contacts du support, frais, crédit minimum, bonus de recharge |
| GET | `/driver/options` (public) | | Zones, véhicules, documents demandés |
| PUT | `/driver/profile` | `last_name`, `first_name`, `zone`, `vehicle` | Étape 1 |
| POST | `/driver/documents/{type}` (multipart) | `file`, `expires_at` (permis et assurance) | Étape 2, ou renvoi d'un document refusé |
| POST | `/driver/submission` | | Envoie le dossier |

### Back-office (`/api/v1/admin`)

Les écrans sont dans [`back-office/`](../back-office/README.md), un projet séparé qui appelle ces routes.

Les jetons de l'équipe et ceux des applications mobiles sont séparés : l'un ne marche jamais à la place de l'autre.

| Méthode | Route | Corps | Permission |
|---|---|---|---|
| POST | `/auth/login` (public) | `email`, `password` | Renvoie `challenge` et `step` : `code`, ou `setup` avec `otpauth_url` (QR code à afficher) et `secret` |
| POST | `/auth/verify` (public) | `challenge`, `code` (6 chiffres) | Renvoie `token` et `staff` |
| GET | `/me` | | Toute l'équipe |
| PUT | `/auth/password` | `current_password`, `password`, `password_confirmation` (12 caractères au moins) | Toute l'équipe. Obligatoire si `must_change_password` |
| DELETE | `/auth/token` | | Toute l'équipe |
| GET, POST | `/staff` | `email`, `last_name`, `first_name`, `role` | `manage_team`. La création renvoie `temporary_password`, affiché une seule fois |
| PATCH | `/staff/{id}` | `last_name`, `first_name`, `role`, `active` | `manage_team` |
| POST | `/staff/{id}/reset` | | `manage_team`. Téléphone ou mot de passe perdu |
| GET, PUT | `/roles`, `/roles/{role}` | `permissions` | `manage_team` |
| GET | `/settings` | | `manage_pricing`. Paramètres par groupe, avec nom, unité, limites et valeur par défaut |
| PUT | `/settings` | `values` (clé → valeur) | `manage_pricing`. Tout est enregistré, ou rien. La durée des sessions demande aussi `view_security` |
| POST | `/settings/simulate` | `values`, `trip` | `manage_pricing`. Prix d'un trajet avant et après, sans rien enregistrer |
| GET | `/exports/{type}` | `from`, `to` (un an au plus) | `export_data`. Fichier CSV de `deliveries`, `credit`, `drivers` ou `clients`, inscrit au journal |
| GET | `/audit-logs` | `action`, `from`, `to` | `view_security`. Chaque ligne a un `label`, des `details` et la personne concernée (`subject`) |
| GET | `/drivers`, `/drivers/{id}` | `status`, `q` (nom, code ou téléphone) | `review_drivers`. Le dossier résume l'activité (`activity` : crédit, note, courses, 30 derniers jours) |
| GET | `/drivers/{id}/transactions` | | `review_drivers`. Mouvements de crédit, avec l'agent et le motif |
| GET | `/drivers/{id}/deliveries` | | `review_drivers` et `view_orders`. Courses et notes, sans numéro de téléphone |
| GET | `/drivers/{id}/documents/{type}` | | `review_drivers`. Affiche l'image et note son ouverture |
| POST | `/drivers/{id}/documents/{type}/approve` ou `reject` | `reason` (pour `reject`) | `review_drivers` |
| POST | `/drivers/{id}/block` ou `unblock` | `reason`, `note` | `review_drivers` |
| GET | `/clients`, `/clients/{id}` | `status`, `q` (nom ou téléphone) | `block_clients`. La fiche résume l'activité (`activity`) |
| GET | `/clients/{id}/deliveries` | | `block_clients` et `view_orders`. Courses et notes, sans le numéro du destinataire |
| POST | `/clients/{id}/block` ou `unblock` | `reason`, `note` | `block_clients` |
| GET | `/deliveries` | `state` (`open`, `ongoing`, `delivered`, `disputed`, `cancelled`), `q` (nom, téléphone, code, adresse), `from`, `to` | `view_orders` |
| GET | `/deliveries/{id}`, `/deliveries/{id}/photos/{pickup ou delivery}` | | `view_orders`. Dossier complet : téléphones, étapes, offres, calcul du prix, litiges |
| GET | `/disputes` | `status` (`open`, `resolved`) | `resolve_disputes` |
| POST | `/disputes/{id}/resolve` | `resolution` | `resolve_disputes`. La décision est visible par le client et le livreur |
| GET | `/recharges`, `/recharges/driver/{code}` | | `recharge_drivers`. La seconde montre le nom et le crédit avant d'encaisser |
| POST | `/recharges` | `code`, `amount`, `reference` | `recharge_drivers`. Code 201, ou 200 si la recharge était déjà enregistrée |
| POST | `/recharges/{id}/correct` | `reason` | `correct_recharges` (administrateur). Annule la recharge et son bonus par un mouvement inverse |

- **`reference`** : un UUID créé à l'ouverture du formulaire de recharge, renvoyé à l'identique si l'envoi est répété. La recharge n'est enregistrée qu'une fois.
- **Session** : fermée après 30 minutes sans requête (`staff_session_min`). Une actualisation automatique de l'écran la maintient ouverte.
- **Premier administrateur** : `php artisan express:admin chef@example.ci Tano Yves` affiche un mot de passe temporaire. La même commande redonne l'accès à un administrateur bloqué dehors.

### Temps réel

Se connecter à Reverb (protocole Pusher) avec `REVERB_APP_KEY`, puis s'abonner au canal privé `private-user.{id}`. L'autorisation se demande à `POST /api/v1/broadcasting/auth` avec le jeton.

| Événement | Destinataire | Contenu | À faire |
|---|---|---|---|
| `delivery.requested` | Livreur | `id` | Recharger `GET /driver/requests` |
| `driver.moved` | Client, pendant la course | `id`, `lat`, `lng`, `eta_s` (secondes jusqu'au prochain arrêt) | Déplacer le livreur sur la carte |
| `credit.updated` | Livreur | `balance` | Recharger `GET /driver/wallet` |
| `delivery.updated` | Client et livreurs concernés | `id`, `status` | Recharger la course |

Après une coupure, recharger les mêmes routes : les événements manqués ne sont pas renvoyés.

### Brancher l'application client

Correspondance avec les sources de données de `express-mobile/apps/express_client` :

| Méthode de l'application | API |
|---|---|
| `requestOtp`, `verifyOtp` | `/auth/otp`, `/auth/otp/verify` avec `account_type: client`. Garder le `token` reçu |
| `completeProfile` | `PUT /client/profile` |
| `searchPlaces`, `resolvePlace` | `/client/places`, `/client/places/{id}` |
| `quote` | `POST /client/quotes`. Garder `id` : la demande en a besoin |
| `placeOrder` | `POST /client/deliveries` avec ce `quote_id`, et les adresses en texte au lieu des identifiants de lieux |
| `watchOffers`, `watchTracking` | `GET /client/deliveries/{id}` (`offers`, `status`, `driver`), à recharger à chaque `delivery.updated` ; `driver.moved` pour la position |
| `acceptOffer`, `cancel` | `/client/deliveries/{id}/offers/{offer}/accept`, `/client/deliveries/{id}/cancel` |

À changer dans l'application :

- **Prix** : afficher `price`, `min` et `max` de chaque mode du devis. Les calculer dans l'application donnerait d'autres montants, parfois sous le minimum de 700 F, et la demande serait refusée (`invalid_price`).
- **Annulation** : demander un motif après le choix d'un livreur (`reason`).
- **Statut `accepted`** : le livreur est choisi mais pas encore parti. L'application ne connaît pas cette étape ; l'afficher comme `to_pickup`.
- **Note** : `rating` vaut `null` tant que le livreur n'a pas été noté.
- **Clé Google** : la recherche passe par l'API, la clé de recherche n'a plus à être dans l'application.

### Brancher l'application livreur

Correspondance avec les sources de données de `express-mobile/apps/express_driver` :

| Méthode de l'application | API |
|---|---|
| `requestOtp`, `verifyOtp` | `/auth/otp`, `/auth/otp/verify` avec `account_type: driver`. Garder le `token` reçu |
| `submitApplication` | `PUT /driver/profile`, puis `POST /driver/documents/{type}` pour chaque photo, puis `POST /driver/submission` |
| `ensureCredit` | `PUT /driver/availability`, qui renvoie `insufficient_credit` si le crédit est trop bas |
| `watchRequests` | `GET /driver/requests`, à recharger à chaque `delivery.requested` et `delivery.updated` |
| `accept` | `POST /driver/requests/{id}/offers` |
| `advance` | `start`, `pickup`, `depart` puis `deliver` sur `/driver/deliveries/{id}`. Le règlement est dans `settlement` (`cash`, `fee`, `net`) |
| `watchWallet` | `GET /driver/wallet`, à recharger à chaque `credit.updated` |

Au démarrage, `GET /driver/deliveries?state=ongoing` retrouve la course en cours.

À changer dans l'application :

- **Permis et assurance** : demander leur date d'expiration (`expires_at`). Sans elle, l'envoi est refusé.
- **Accepter n'est pas être choisi** : après une réponse, attendre que le client choisisse. La course commence quand `delivery.updated` annonce `accepted` et qu'elle apparaît dans `GET /driver/deliveries?state=ongoing`.
- **Contre-offre** : utiliser `min_price`, `max_price` et `price_step` de la demande, au lieu de les calculer. Trois contre-offres au plus (`counters_left`).
- **Étapes** : appeler `start` quand le livreur part vers le retrait. « J'ai récupéré le colis » correspond à `pickup` suivi de `depart`, qui envoie le SMS au destinataire. L'étape `to_dropoff` de l'application regroupe `picked_up` et `delivering`.
- **Position** : envoyer `PUT /driver/location` au moins une fois par minute en ligne, et la position au moment de `deliver`.
- **Frais** : 12 % et non 10 %. Utiliser `fee_pct` et `settlement`.
- **Recharge par appel** : `GET /driver/config` donne le numéro à appeler (`support.phone`) et les numéros de dépôt (`recharge.deposit_numbers`). L'agent crédite dans le back-office avec le code livreur et la référence du dépôt.
- **Recharge dans l'application** : `recharge.online` donne les montants et opérateurs (`null` si désactivé). `POST /driver/payments` (`amount`, `method`) renvoie `checkout_url`, à ouvrir dans le navigateur. `GET /driver/payments/{id}` donne `status` : `pending`, `succeeded` ou `failed`.
- **Annulation** : ajouter le bouton, avec un motif (`POST /driver/deliveries/{id}/cancel`).
- **Zones** : l'application en propose 5, l'API 13 (`/driver/options`).

### Paiement en ligne

| `PAYMENT_DRIVER` | Effet |
|---|---|
| vide | Pas de paiement dans l'application, recharge par appel seulement |
| `simulator` | Page d'essai « Réussir / Échouer » servie par l'API. Refusé quand `APP_ENV=production` |
| `jeko` | Argent réel : Jeko n'a pas de bac à sable |

Pour Jeko, renseigner `JEKO_API_KEY`, `JEKO_API_KEY_ID`, `JEKO_STORE_ID` et `JEKO_WEBHOOK_SECRET`, puis déclarer `https://<api>/api/v1/webhooks/jeko` dans Dashboard Business > Paramètres > API & Webhooks. `APP_URL` doit être en HTTPS. La file d'attente doit tourner : elle rattrape les confirmations perdues.

### Écran à afficher selon `status`

| `status` | Client | Livreur |
|---|---|---|
| `onboarding` | Saisie du nom | Étapes 1 et 2 |
| `pending_review` | | « Documents en cours de validation » |
| `active` | Accueil | Accueil |
| `blocked` | « Votre compte est bloqué » (voir `block`) | idem |

### Erreurs

Une erreur métier renvoie un `code` stable et un `message` en français : `otp_throttled` (avec `retry_after`), `wrong_account_type`, `account_not_active`, `account_blocked`, `profile_locked`, `document_locked`, `already_submitted`, `incomplete_application` (avec `missing`), `quote_expired`, `mode_unavailable`, `invalid_price` (avec `min`, `max`, `step`), `already_requested`, `request_closed`, `driver_unavailable`, `no_counters_left`, `offer_unavailable`, `already_cancelled`, `reason_required`, `insufficient_credit` (avec `credit`, `minimum`), `invalid_step` (avec `status` : recharger la course), `too_far` (avec `distance_m`, `maximum_m`), `wrong_code`, `code_locked`, `already_delivered`, `dispute_unavailable`, `rating_unavailable`, `already_rated`, `places_unavailable`, `storage_failed`. Back-office : `login_throttled` (avec `retry_after`), `password_change_required`, `permission_denied`, `own_account`, `role_locked`, `document_not_opened`, `document_expired`, `already_reviewed`, `not_submitted`, `not_blocked`, `reference_reused`, `already_corrected`. Les erreurs de saisie suivent le format 422 de Laravel (`errors`).

## Distances, durées et communes

- `MAPS_DRIVER=estimate` (défaut) : vol d'oiseau × 1,3 à 23 km/h, sans compte ni coût.
- `MAPS_DRIVER=google` avec `GOOGLE_MAPS_KEY` : Routes API (avec trafic), Places API (New) et Geocoding API, à activer toutes les trois. En cas de panne, l'estimation et les lieux populaires prennent le relais.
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
- Conserver `APP_KEY` en lieu sûr : elle chiffre la double authentification de l'équipe. La perdre oblige à la refaire pour tout le monde.
- Déclarer dans `TRUSTED_PROXIES` l'adresse du serveur du back-office et celle du proxy, sinon le journal et les limites de connexion voient leur adresse au lieu de celle de l'agent. Ne pas y mettre `*` : n'importe qui pourrait alors annoncer une fausse adresse.
- Choisir la carte (`MAPS_DRIVER`).
- Renseigner les variables `SUPPORT_*` affichées aux comptes bloqués.
