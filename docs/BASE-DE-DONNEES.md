# Express : base de données

État au 16 décembre 2026, relevé sur la base PostgreSQL 17 de développement. La base couvre le socle, les comptes, les devis, la négociation, le **suivi des courses**, les **litiges**, les **notes** le **crédit** (recharges et frais) et l'**équipe** du back-office. Les courses groupées n'y sont pas encore (voir [section 7](#7-ce-qui-nest-pas-encore-en-base)).

Les migrations de `backend/database/migrations` font foi. Toute migration doit mettre ce document à jour.

## 1. Vue d'ensemble

```mermaid
erDiagram
    users ||--o| driver_profiles : "a un profil livreur"
    users ||--o{ driver_documents : "envoie"
    users ||--o{ personal_access_tokens : "se connecte avec"
    users ||--o{ quotes : "demande un prix"
    users ||--o{ credit_transactions : "recharge"
    staff ||--o{ credit_transactions : "encaisse"
    users ||--o{ deliveries : "cliente ou livreuse"
    quotes ||--o{ deliveries : "fixe la fourchette"
    deliveries ||--o{ offers : "recoit"
    deliveries ||--o{ delivery_broadcasts : "est diffusee"
    deliveries ||--o{ delivery_status_changes : "change de statut"
    users ||--o{ offers : "propose"
    deliveries ||--o{ disputes : "donne lieu a"
    deliveries ||--o{ credit_transactions : "coute des frais"

    users {
        bigint id PK
        varchar account_type
        varchar phone
        varchar last_name
        varchar first_name
        varchar status
        varchar block_reason
        text block_note
        timestamp blocked_at
    }
    driver_profiles {
        bigint id PK
        bigint user_id FK
        varchar code UK
        varchar zone
        varchar vehicle
        timestamp submitted_at
    }
    driver_documents {
        bigint id PK
        bigint user_id FK
        varchar type
        varchar path
        varchar status
        text rejection_reason
        date expires_at
        timestamp opened_at
        timestamp reviewed_at
    }
    quotes {
        varchar id PK
        bigint user_id FK
        varchar pickup_zone
        varchar vehicle
        integer distance_m
        integer duration_s
        jsonb modes
        jsonb breakdown
        timestamp expires_at
    }
    personal_access_tokens {
        bigint id PK
        varchar tokenable_type
        bigint tokenable_id
        varchar token UK
    }
    otp_codes {
        bigint id PK
        varchar phone
        varchar account_type
        varchar code_hash
    }
    settings {
        varchar key PK
        jsonb value
    }
    audit_logs {
        bigint id PK
        varchar action
        varchar actor_type
        bigint actor_id
        varchar subject_type
        bigint subject_id
        jsonb properties
    }
```

| Table | Contenu | Alimentée par |
|---|---|---|
| `users` | Comptes client et livreur | Première connexion |
| `driver_profiles` | Code, zone et véhicule du livreur | Étape 1 de l'inscription |
| `driver_documents` | Les 5 documents du livreur | Étape 2 de l'inscription |
| `quotes` | Prix calculés pour un trajet | Choix de la destination |
| `deliveries` | Demandes et courses | Client qui propose un prix |
| `offers` | Réponses des livreurs | Accord ou contre-offre |
| `delivery_broadcasts` | Livreurs ayant reçu chaque demande | Vagues de diffusion |
| `delivery_status_changes` | Historique des statuts | Chaque changement |
| `credit_transactions` | Mouvements de crédit des livreurs | Recharges, frais de course |
| `disputes` | Litiges | Client, livreur ou destinataire |
| `otp_codes` | Codes de connexion envoyés par SMS | Demande de code |
| `personal_access_tokens` | Jetons de connexion, un par appareil connecté | Code vérifié |
| `settings` | Paramètres modifiés par rapport aux valeurs par défaut | Changement d'un paramètre |
| `audit_logs` | Journal d'audit | Connexions de l'équipe, validations, blocages, recharges, paramètres |
| `staff` | Membres de l'équipe | Back-office |
| `role_permissions` | Droits des rôles du back-office | Changement de droits |

Trois tables n'ont volontairement aucune clé étrangère. `otp_codes` existe avant le compte et s'y rattache par le couple `phone` + `account_type`. `personal_access_tokens` et `audit_logs` utilisent des relations polymorphes (`*_type` + `*_id`), que PostgreSQL ne peut pas contrôler.

## 2. Conventions

- **Dates** : `timestamp` sans fuseau, enregistré en UTC. Abidjan est à UTC+0 toute l'année, l'heure en base est donc l'heure locale.
- **Téléphones** : format E.164, `+225` suivi de 10 chiffres (mobiles en 01, 05 et 07).
- **Listes de valeurs** : stockées en texte et définies par les enums PHP de `backend/app/Enums`. Une contrainte `CHECK` (`<table>_<colonne>_check`) refuse toute autre valeur : ajouter une valeur à un enum demande aussi une migration, et un test le vérifie. Exception : `zone`, dont la liste est dans `config/express.php`.
- **Relations polymorphes** : `*_type` contient un nom court (`user`, `staff`, `driver_document`, `dispute`) déclaré dans `AppServiceProvider`, jamais un nom de classe PHP. Tout nouveau modèle lié de cette façon doit y être ajouté.
- **`created_at` et `updated_at`** : gérés par Laravel, présents sur toutes les tables métier. Les historiques (`audit_logs`, `credit_transactions`, `delivery_broadcasts`, `delivery_status_changes`) n'ont que `created_at`. Ils ne sont pas répétés ci-dessous.

## 3. Tables métier

### 3.1 `users`

Un compte client ou livreur. Une même personne peut avoir les deux avec le même numéro : ce sont alors deux lignes. L'équipe du back-office n'est pas dans cette table.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `account_type` | varchar(20) | non | `client`, `driver` |
| `phone` | varchar(20) | non | Numéro E.164 |
| `last_name` | varchar(100) | oui | Vide tant que le profil n'est pas saisi |
| `first_name` | varchar(100) | oui | Idem |
| `status` | varchar(20) | non | Voir [section 4](#4-cycle-de-vie-dun-compte) |
| `block_reason` | varchar(30) | oui | Motif, renseigné seulement si `status = blocked` |
| `block_note` | text | oui | Précision affichée à l'utilisateur |
| `blocked_at` | timestamp | oui | Date du blocage |

- **Unicité** : (`phone`, `account_type`). **Index** : `status`.
- **`status`** : `onboarding`, `pending_review` (livreur seulement), `active`, `blocked`.
- **Contrainte `users_block_check`** : `block_reason` est renseigné si, et seulement si, `status = blocked`.
- **`block_reason`** : `documents_expired`, `behaviour`, `fraud`, `non_payment`, `other`.

### 3.2 `driver_profiles`

Prolonge `users` pour un livreur (une ligne au plus par compte).

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `user_id` | bigint | non | Vers `users.id`, suppression en cascade |
| `code` | varchar(10) | non | Code donné pour une recharge par appel, ex. `KY-4408`. Ne change jamais |
| `zone` | varchar(30) | non | Clé de `config/express.php`, ex. `cocody` |
| `vehicle` | varchar(20) | non | `moto`, `tricycle`, `car` |
| `has_insulated_bag` | boolean | non | Le livreur déclare avoir un sac isotherme |
| `submitted_at` | timestamp | oui | Date d'envoi du dossier, vide avant l'envoi |
| `is_online` | boolean | non | Le livreur accepte des demandes |
| `lat`, `lng` | numeric, numeric | oui | Dernière position connue |
| `located_at` | timestamp | oui | Date de cette position. Au-delà de 2 minutes, le livreur ne reçoit plus rien |

- **Unicité** : `user_id`, `code`. **Index** : `zone`, (`is_online`, `lat`, `lng`).

### 3.3 `driver_documents`

Une ligne par type de document et par livreur. Renvoyer un document **remplace** la ligne et supprime l'ancien fichier.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `user_id` | bigint | non | Vers `users.id`, suppression en cascade |
| `type` | varchar(30) | non | `identity`, `license`, `registration`, `insurance`, `photo` |
| `path` | varchar(255) | non | Chemin sur le disque privé. Jamais renvoyé par l'API |
| `status` | varchar(20) | non | `pending`, `approved`, `rejected` |
| `rejection_reason` | text | oui | Motif du refus, affiché au livreur |
| `expires_at` | date | oui | Permis et assurance seulement. Valable jusqu'à la fin de ce jour |
| `opened_at` | timestamp | oui | Première ouverture par un administrateur, obligatoire avant toute décision |
| `reviewed_at` | timestamp | oui | Date de la décision |

- **Unicité** : (`user_id`, `type`). **Index** : `expires_at`, pour le contrôle quotidien.

### 3.4 `quotes`

Un devis : les prix de tous les modes pour un trajet, figés au moment du calcul.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | character(26) | non | Clé primaire, ULID |
| `user_id` | bigint | non | Client, vers `users.id`, suppression en cascade |
| `pickup_lat`, `pickup_lng` | numeric, numeric | non | Position du retrait, 6 décimales |
| `pickup_zone` | varchar(30) | oui | Commune du retrait, vide hors des communes connues |
| `dropoff_lat`, `dropoff_lng` | numeric, numeric | non | Position de la livraison |
| `vehicle` | varchar(20) | non | `moto`, `tricycle`, `car` |
| `distance_m` | integer | non | Distance en mètres |
| `duration_s` | integer | non | Durée en secondes, trafic compris |
| `route_source` | varchar(20) | non | `google` ou `estimate` (vol d'oiseau) |
| `polyline` | text | oui | Tracé à dessiner, au format Google. Vide sur les anciens devis |
| `price_step` | integer | non | Pas de prix au moment du calcul |
| `modes` | jsonb | non | Par mode : `key`, `label`, `minutes`, `price`, `min`, `max`, en francs CFA |
| `breakdown` | jsonb | non | Détail du calcul et paramètres utilisés. Jamais renvoyé par l'API |
| `expires_at` | timestamp | non | 10 minutes après le calcul |

- **Index** : (`user_id`, `created_at`).
- Les devis ne sont pas encore purgés, alors qu'ils contiennent des positions : durée de conservation à fixer.

### 3.5 `deliveries`

Une demande, qui devient une course quand le client choisit un livreur. Le trajet et la fourchette sont copiés du devis.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | character(26) | non | Clé primaire, ULID |
| `client_id` | bigint | non | Vers `users.id` |
| `driver_id` | bigint | oui | Livreur choisi, vers `users.id` |
| `quote_id` | character(26) | non | Vers `quotes.id` |
| `status` | varchar(20) | non | `requested`, `negotiating`, `accepted`, `to_pickup`, `picked_up`, `delivering`, `delivered`, `cancelled`, `disputed` |
| `mode`, `mode_label` | varchar(30), varchar(50) | non | Clé et nom du mode au moment de la demande |
| `mode_minutes` | integer | non | Délai annoncé |
| `vehicle` | varchar(20) | non | `moto`, `tricycle`, `car` |
| `pickup_lat`, `pickup_lng` | numeric, numeric | non | Position du retrait |
| `pickup_address` | varchar(255) | non | Adresse saisie |
| `dropoff_lat`, `dropoff_lng` | numeric, numeric | non | Position de la livraison |
| `dropoff_address` | varchar(255) | non | Adresse saisie |
| `distance_m`, `duration_s` | integer, integer | non | Trajet, en mètres et en secondes |
| `recipient_phone` | varchar(20) | non | Destinataire, montré au livreur choisi seulement |
| `recipient_name` | varchar(100) | oui | Facultatif : l'application ne demande que le numéro |
| `needs_insulated_bag` | boolean | non | Réserve la demande aux livreurs équipés |
| `note` | varchar(500) | oui | Consigne du client |
| `recommended_price` | integer | non | Prix recommandé, en francs CFA |
| `min_price`, `max_price`, `price_step` | integer, integer, integer | non | Fourchette et pas de prix |
| `proposed_price` | integer | non | Prix proposé par le client |
| `final_price` | integer | oui | Prix de l'offre choisie, ne change plus |
| `respond_until` | timestamp | non | Fin des réponses des livreurs |
| `expires_at` | timestamp | non | Fin du choix du client |
| `accepted_at`, `cancelled_at` | timestamp, timestamp | oui | Dates de l'accord et de l'annulation |
| `cancelled_by` | varchar(20) | oui | `client`, `driver`, `expiration` |
| `cancel_reason` | varchar(255) | oui | Obligatoire après l'accord |
| `fee_amount` | integer | oui | Frais Express, figés à l'accord |
| `tracking_token` | varchar(32) | oui | Lien de suivi du destinataire, unique |
| `delivery_code` | varchar(4) | oui | Code de remise, seulement si `proof_code` est activé |
| `pickup_photo_path`, `delivery_photo_path` | varchar(255), varchar(255) | oui | Photos sur le disque privé |
| `delivered_at` | timestamp | oui | Date de la livraison |
| `recipient_confirmed_at` | timestamp | oui | Le destinataire a répondu « Reçu » |
| `rating` | smallint | oui | Note du livreur par le client, de 1 à 5. La moyenne est calculée à la lecture |
| `rating_comment` | varchar(500) | oui | Commentaire du client |
| `rated_at` | timestamp | oui | Date de la note |
| `client_rating` | smallint | oui | Note du client par le livreur, de 1 à 5. Pas montrée au client |
| `client_rating_comment` | varchar(500) | oui | Commentaire du livreur |
| `client_rated_at` | timestamp | oui | Date de cette note |

- **Contraintes** : à partir de `accepted`, une course a un livreur et un prix final ; `delivered_at` est renseigné si, et seulement si, la course est livrée ou en litige ; `cancelled_by` est renseigné si, et seulement si, la course est annulée ; `rating` et `client_rating` vont de 1 à 5 et seulement après la livraison.
- **Unicité** : une seule demande non annulée par devis. **Index** : `status`, (`client_id`, `created_at`), (`driver_id`, `status`).
- Un compte lié à une course ou à un mouvement de crédit ne peut pas être supprimé de la base : il faudra l'anonymiser.

### 3.6 `offers`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `delivery_id` | character(26) | non | Vers `deliveries.id` |
| `driver_id` | bigint | non | Vers `users.id` |
| `price` | integer | non | Prix, en francs CFA |
| `is_counter` | boolean | non | Faux si le livreur accepte le prix du client |
| `status` | varchar(20) | non | `pending`, `accepted`, `rejected`, `replaced`, `withdrawn`, `expired` |
| `pickup_distance_m`, `pickup_eta_s` | integer, integer | non | Distance et délai estimés jusqu'au retrait |

- **Unicité** : une seule offre `pending` par livreur et par course. **Index** : (`delivery_id`, `driver_id`), (`driver_id`, `status`).

### 3.7 `delivery_broadcasts`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `delivery_id` | character(26) | non | Vers `deliveries.id` |
| `driver_id` | bigint | non | Vers `users.id` |
| `wave` | smallint | non | Numéro de la vague, à partir de 0 |
| `created_at` | timestamp | non | Date d'envoi |

- **Unicité** : (`delivery_id`, `driver_id`). **Index** : `driver_id`.

### 3.8 `delivery_status_changes`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `delivery_id` | character(26) | non | Vers `deliveries.id` |
| `status` | varchar(20) | non | Nouveau statut |
| `user_id` | bigint | oui | Auteur, vide pour une expiration |
| `created_at` | timestamp | non | Date du changement |

- **Index** : `delivery_id`.

### 3.9 `credit_transactions`

Le crédit d'un livreur est la **somme** de ses mouvements. Un mouvement ne se modifie pas : on le corrige par un autre.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `driver_id` | bigint | non | Vers `users.id` |
| `type` | varchar(20) | non | `recharge`, `bonus`, `fee`, `correction` |
| `amount` | integer | non | Francs CFA, négatif pour un débit |
| `delivery_id` | character(26) | oui | Course concernée, obligatoire pour `fee` |
| `staff_id` | bigint | oui | Agent qui a vérifié le dépôt ou annulé, vers `staff.id`. Vide pour un paiement dans l'application ou une commande du serveur |
| `reference` | uuid | oui | Identifiant d'une recharge, partagé avec son bonus. C'est `payments.id` pour un paiement dans l'application |
| `deposit_reference` | varchar(50) | oui | Référence du dépôt Mobile Money, en majuscules et sans espaces. Seulement pour `recharge` |
| `corrects_id` | bigint | oui | Recharge annulée, vers `credit_transactions.id`. Seulement pour `correction` |
| `reason` | text | oui | Motif de l'annulation. Seulement pour `correction` |
| `created_at` | timestamp | non | Date du mouvement |

- **Unicité** : un seul mouvement `fee` par course ; (`reference`, `type`), pour qu'une recharge envoyée deux fois ne compte qu'une fois ; `corrects_id`, pour qu'elle ne s'annule qu'une fois. **Index** : (`driver_id`, `created_at`).
- **Contrainte `credit_transactions_correction_check`** : `corrects_id` et `reason` sont renseignés si, et seulement si, `type = correction`, et le montant est négatif.
- `deposit_reference` n'a pas d'index unique : un dépôt ne se crédite qu'une fois, sauf si la recharge a été annulée. `DriverCredit` le vérifie sous verrou.
- Le solde peut passer sous zéro : légèrement, quand 12 % d'une course chère dépassent le crédit minimum de 500 F, ou davantage après l'annulation d'une recharge déjà utilisée.

### 3.10 `disputes`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `delivery_id` | character(26) | non | Vers `deliveries.id` |
| `opened_by` | varchar(20) | non | `client`, `driver`, `recipient` |
| `user_id` | bigint | oui | Auteur, vide pour le destinataire qui n'a pas de compte |
| `category` | varchar(20) | non | `not_received`, `damaged`, `extra_charge`, `unpaid`, `other` |
| `description` | text | oui | Détails |
| `resolution` | text | oui | Décision du support |
| `resolved_at` | timestamp | oui | Vide tant que le litige est ouvert |

- **Unicité** : un seul litige ouvert par course. **Index** : `delivery_id`.
- À la résolution, la course revient à `delivered`.

### 3.11 `settings`

Ne contient que les valeurs **modifiées** : une table vide est normale. Les valeurs par défaut sont dans `backend/config/express.php` et leur liste dans [REGLES.md, section 11](REGLES.md#11-paramètres-réglables-dans-le-back-office).

| Colonne | Type | Null | Description |
|---|---|---|---|
| `key` | varchar(255) | non | Clé primaire, ex. `fee_pct`, `mode.urgent.price_pct` |
| `value` | jsonb | non | Nombre, booléen ou nom d'un mode |

À modifier uniquement par `App\Services\Settings`, qui contrôle la valeur et remplit le journal. Une modification en SQL échappe à l'audit.

### 3.12 `audit_logs`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `action` | varchar(50) | non | Voir ci-dessous |
| `actor_type`, `actor_id` | varchar(255), bigint | oui | Auteur. Vide pour une commande ou une tâche planifiée |
| `subject_type`, `subject_id` | varchar(255), bigint | oui | Objet concerné. Vide pour un paramètre |
| `properties` | jsonb | non | Détails de l'action |
| `ip_address` | varchar(45) | oui | Vide pour une commande ou une tâche planifiée |
| `created_at` | timestamp | non | Date de l'action |

- **Index** : `action`, `created_at`, (`actor_type`, `actor_id`), (`subject_type`, `subject_id`).

| `action` | Sujet | `properties` |
|---|---|---|
| `staff.login` | Membre | |
| `staff.login_failed` | Membre, vide si l'adresse est inconnue | `email`, `step` |
| `staff.created` | Membre | `email`, `role` |
| `staff.updated` | Membre | Pour chaque champ : ancienne et nouvelle valeur |
| `staff.access_reset`, `staff.password_changed` | Membre | |
| `role.updated` | | `role`, `old`, `new` |
| `document.opened` | Document | `type` (première ouverture seulement) |
| `document.approved` | Document | `type` |
| `document.rejected` | Document | `type`, `reason` |
| `account.activated` | Compte | |
| `account.blocked` | Compte | `reason`, `note` |
| `account.unblocked` | Compte | |
| `dispute.resolved` | Litige | `resolution` |
| `credit.recharged` | Compte | `amount`, `bonus` |
| `credit.corrected` | Compte | `recharge_id`, `amount`, `reason` |
| `setting.updated` | | `key`, `old`, `new` |

### 3.13 `staff`

Membres de l'équipe, séparés des clients et des livreurs.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `email` | varchar(255) | non | Identifiant de connexion, en minuscules |
| `last_name`, `first_name` | varchar(100), varchar(100) | non | Nom et prénom |
| `role` | varchar(20) | non | `admin`, `operations`, `support`, `finance` |
| `password` | varchar(255) | non | Empreinte bcrypt |
| `must_change_password` | boolean | non | Vrai tant que le mot de passe est temporaire |
| `two_factor_secret` | text | oui | Clé de la double authentification, chiffrée avec `APP_KEY`. Vide avant la première connexion |
| `two_factor_last_step` | bigint | oui | Période du dernier code accepté : un code ne sert qu'une fois |
| `disabled_at` | timestamp | oui | Accès retiré |

- **Unicité** : `email`. Un membre ne se supprime pas, il se désactive : le journal et les recharges gardent son nom.

### 3.14 `role_permissions`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `role` | varchar(20) | non | `operations`, `support`, `finance` |
| `permission` | varchar(30) | non | `view_orders`, `manage_pricing`, `review_drivers`, `recharge_drivers`, `block_clients`, `export_data`, `resolve_disputes` |

- **Clé primaire** : (`role`, `permission`). Le rôle `admin` a toutes les permissions et n'a pas de ligne ici.

### 3.15 `payments`

Recharges payées dans l'application. Le crédit est ajouté dans `credit_transactions` quand `status` passe à `succeeded`.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | uuid | non | Clé primaire, envoyée au prestataire comme référence |
| `driver_id` | bigint | non | Vers `users.id` |
| `amount` | integer | non | Francs CFA, supérieur à 0 |
| `method` | varchar(20) | non | `wave`, `orange`, `mtn`, `moov`, `djamo` |
| `provider` | varchar(20) | non | `jeko` ou `simulator` |
| `provider_id` | varchar(100) | oui | Identifiant de la demande chez Jeko |
| `status` | varchar(20) | non | `pending`, `succeeded`, `failed` |
| `created_at`, `updated_at` | timestamp | oui | Dates |

- `succeeded` est définitif. `failed` peut encore devenir `succeeded` si l'argent arrive après coup.
- **Index** : (`driver_id`, `created_at`).

## 4. Cycle de vie d'un compte

```mermaid
stateDiagram-v2
    [*] --> onboarding : premiere connexion
    onboarding --> active : client, nom et prenom saisis
    onboarding --> pending_review : livreur, dossier envoye
    pending_review --> active : livreur, 5 documents valides
    active --> blocked : blocage manuel ou document expire
    pending_review --> blocked : blocage manuel
    onboarding --> blocked : blocage manuel
    blocked --> active : deblocage ou document renouvele
    blocked --> pending_review : deblocage, documents non valides
    blocked --> onboarding : deblocage, profil incomplet
```

- Au déblocage, le statut est **recalculé**. Débloquer un livreur ne l'active donc jamais si ses documents ne sont pas tous validés et à jour.
- La validation du document renouvelé ne lève que le blocage `documents_expired`, jamais un blocage pour fraude ou autre motif.

## 5. Connexion

### 5.1 `otp_codes`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `phone` | varchar(20) | non | Numéro E.164 |
| `account_type` | varchar(20) | non | Un code client n'ouvre pas un compte livreur |
| `code_hash` | varchar(64) | non | Empreinte HMAC-SHA256 du code, jamais le code en clair |
| `attempts` | smallint | non | Essais effectués, 5 au plus |
| `expires_at` | timestamp | non | 5 minutes après l'envoi |
| `consumed_at` | timestamp | oui | Date d'utilisation : un code ne sert qu'une fois |

- **Index** : (`phone`, `created_at`), qui sert aux limites d'envoi (1 par minute, 5 par heure, 10 par jour).
- Seul le dernier code envoyé est valable. Les lignes de plus de 2 jours sont supprimées chaque jour.

### 5.2 `personal_access_tokens`

Table de Laravel Sanctum.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `tokenable_type`, `tokenable_id` | varchar(255), bigint | non | Compte propriétaire |
| `name` | text | non | Nom de l'appareil |
| `token` | varchar(64) | non | Empreinte SHA-256 du jeton, unique |
| `abilities` | text | oui | Droits du jeton, non utilisés |
| `last_used_at` | timestamp | oui | Dernière utilisation |
| `expires_at` | timestamp | oui | Toujours vide : les jetons n'expirent pas |

## 6. Tables techniques de Laravel

À ne pas modifier à la main.

| Table | Rôle |
|---|---|
| `jobs`, `job_batches`, `failed_jobs` | File d'attente (SMS de notification), lots, échecs |
| `cache`, `cache_locks` | Cache, limites de requêtes et verrous d'envoi des codes |
| `sessions` | Sessions web, inutilisées par l'API mobile |
| `migrations` | Historique des migrations |

## 7. Ce qui n'est pas encore en base

Noms et découpage **proposés**, à préciser au moment de construire chaque partie.

| Domaine | Tables envisagées | Règles |
|---|---|---|
| Itinéraires groupés | `route_stops` | Sections 7 et 8 |

Deux principes à tenir : les montants en **francs CFA entiers** (jamais de décimales), et un crédit calculé à partir d'un **historique de mouvements** jamais modifié, pour pouvoir justifier chaque solde.

## 8. Points à améliorer

| # | Constat | Conséquence | Correction proposée |
|---|---|---|---|
| 1 | Supprimer un compte laisse ses photos sur le disque et ses jetons en base | Données personnelles conservées à tort | Suppression de compte gérée par l'application |
| 2 | Rien n'empêche de modifier ou d'effacer `audit_logs` | Journal contestable | Droits PostgreSQL en ajout seul pour l'application |
| 3 | L'ancien fichier est effacé quand un document est renvoyé | Impossible de revoir une pièce refusée ou périmée en cas de litige | À décider : conserver ou non les anciennes versions |

**À faire valider par un juriste local** : la durée de conservation des pièces d'identité, des numéros de téléphone et du journal d'audit. Aucune durée n'est définie aujourd'hui, sauf pour `otp_codes`.

## 9. Requêtes utiles

```sh
cd backend && docker compose exec postgres psql -U express
```

```sql
-- Dossiers livreur en attente, du plus ancien au plus récent
SELECT p.code, u.last_name, u.first_name, p.zone, p.submitted_at
FROM driver_profiles p
JOIN users u ON u.id = p.user_id
WHERE u.status = 'pending_review'
ORDER BY p.submitted_at;

-- Permis et assurances qui expirent dans les 30 jours
SELECT p.code, u.phone, d.type, d.expires_at
FROM driver_documents d
JOIN users u ON u.id = d.user_id
JOIN driver_profiles p ON p.user_id = u.id
WHERE d.status = 'approved'
  AND d.expires_at BETWEEN CURRENT_DATE AND CURRENT_DATE + 30
ORDER BY d.expires_at;

-- Historique d'un compte
SELECT created_at, action, properties
FROM audit_logs
WHERE subject_type = 'user' AND subject_id = 3
ORDER BY created_at;
```
