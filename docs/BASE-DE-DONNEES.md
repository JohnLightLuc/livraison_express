# Express : base de données

État au 16 décembre 2026, relevé sur la base PostgreSQL 17 de développement. La base couvre le socle, les comptes et les **devis** (prix recommandé). Les courses, la négociation et le crédit n'y sont pas encore (voir [section 7](#7-ce-qui-nest-pas-encore-en-base)).

Les migrations de `backend/database/migrations` font foi. Toute migration doit mettre ce document à jour.

## 1. Vue d'ensemble

```mermaid
erDiagram
    users ||--o| driver_profiles : "a un profil livreur"
    users ||--o{ driver_documents : "envoie"
    users ||--o{ personal_access_tokens : "se connecte avec"
    users ||--o{ quotes : "demande un prix"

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
| `otp_codes` | Codes de connexion envoyés par SMS | Demande de code |
| `personal_access_tokens` | Jetons de connexion, un par appareil connecté | Code vérifié |
| `settings` | Paramètres modifiés par rapport aux valeurs par défaut | Changement d'un paramètre |
| `audit_logs` | Journal d'audit | Validations, blocages, paramètres |

Trois tables n'ont volontairement aucune clé étrangère. `otp_codes` existe avant le compte et s'y rattache par le couple `phone` + `account_type`. `personal_access_tokens` et `audit_logs` utilisent des relations polymorphes (`*_type` + `*_id`), que PostgreSQL ne peut pas contrôler.

## 2. Conventions

- **Dates** : `timestamp` sans fuseau, enregistré en UTC. Abidjan est à UTC+0 toute l'année, l'heure en base est donc l'heure locale.
- **Téléphones** : format E.164, `+225` suivi de 10 chiffres (mobiles en 01, 05 et 07).
- **Listes de valeurs** : stockées en texte et définies par les enums PHP de `backend/app/Enums`. Une contrainte `CHECK` (`<table>_<colonne>_check`) refuse toute autre valeur : ajouter une valeur à un enum demande aussi une migration, et un test le vérifie. Exception : `zone`, dont la liste est dans `config/express.php`.
- **Relations polymorphes** : `*_type` contient un nom court (`user`, `driver_document`) déclaré dans `AppServiceProvider`, jamais un nom de classe PHP. Tout nouveau modèle lié de cette façon doit y être ajouté.
- **`created_at` et `updated_at`** : gérés par Laravel, présents sur toutes les tables métier, sauf `audit_logs` qui n'a que `created_at`. Ils ne sont pas répétés ci-dessous.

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
| `code` | varchar(10) | non | Code donné à l'agence, ex. `KY-4408`. Ne change jamais |
| `zone` | varchar(30) | non | Clé de `config/express.php`, ex. `cocody` |
| `vehicle` | varchar(20) | non | `motorcycle`, `tricycle`, `car` |
| `submitted_at` | timestamp | oui | Date d'envoi du dossier, vide avant l'envoi |

- **Unicité** : `user_id`, `code`. **Index** : `zone`.

### 3.3 `driver_documents`

Une ligne par type de document et par livreur. Renvoyer un document **remplace** la ligne et supprime l'ancien fichier.

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | bigint | non | Clé primaire |
| `user_id` | bigint | non | Vers `users.id`, suppression en cascade |
| `type` | varchar(30) | non | `identity`, `driving_license`, `vehicle_registration`, `insurance`, `profile_photo` |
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
| `vehicle` | varchar(20) | non | `motorcycle`, `tricycle`, `car` |
| `distance_m` | integer | non | Distance en mètres |
| `duration_s` | integer | non | Durée en secondes, trafic compris |
| `route_source` | varchar(20) | non | `google` ou `estimate` (vol d'oiseau) |
| `price_step` | integer | non | Pas de prix au moment du calcul |
| `modes` | jsonb | non | Par mode : `key`, `label`, `minutes`, `price`, `min`, `max`, en francs CFA |
| `breakdown` | jsonb | non | Détail du calcul et paramètres utilisés. Jamais renvoyé par l'API |
| `expires_at` | timestamp | non | 10 minutes après le calcul |

- **Index** : (`user_id`, `created_at`).
- Les devis ne sont pas encore purgés, alors qu'ils contiennent des positions : durée de conservation à fixer.

### 3.5 `settings`

Ne contient que les valeurs **modifiées** : une table vide est normale. Les valeurs par défaut sont dans `backend/config/express.php` et leur liste dans [REGLES.md, section 11](REGLES.md#11-paramètres-réglables-dans-le-back-office).

| Colonne | Type | Null | Description |
|---|---|---|---|
| `key` | varchar(255) | non | Clé primaire, ex. `fee_pct`, `mode.urgent.price_pct` |
| `value` | jsonb | non | Nombre ou booléen |

À modifier uniquement par `App\Services\Settings`, qui contrôle la valeur et remplit le journal. Une modification en SQL échappe à l'audit.

### 3.6 `audit_logs`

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
| `document.approved` | Document | `type` |
| `document.rejected` | Document | `type`, `reason` |
| `account.activated` | Compte | |
| `account.blocked` | Compte | `reason`, `note` |
| `account.unblocked` | Compte | |
| `setting.updated` | | `key`, `old`, `new` |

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
| Back-office | `staff`, rôles et permissions | Section 12 |
| Crédit livreur | `credit_transactions` (recharges, bonus, frais) | Section 3 |
| Courses | `deliveries`, `delivery_status_changes` | Section 9 |
| Négociation | `offers` | Section 5 |
| Position et disponibilité | `driver_locations` | Section 6 |
| Itinéraires groupés | `route_stops` | Sections 7 et 8 |
| Après la course | `ratings`, `disputes` | Sections 10 et 10 bis |

Deux principes à tenir dès leur création : les montants en **francs CFA entiers** (jamais de décimales), et un crédit calculé à partir d'un **historique de mouvements** jamais modifié, pour pouvoir justifier chaque solde.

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
