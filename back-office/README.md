# Express : back-office

Écrans de l'équipe Express, en Laravel 13, Inertia et React (TypeScript, Tailwind).

Ce projet n'a **pas de base de données**. Il appelle l'API de [`backend/`](../backend/README.md) (`/api/v1/admin`), qui détient les données, les règles métier et les droits.

```
Navigateur  →  back-office/  →  backend/  →  PostgreSQL
```

## Démarrer

Prérequis : PHP 8.3+, Composer, Node 22+, et `backend/` lancé sur le port 8000.

```sh
composer install
npm install
cp .env.example .env && php artisan key:generate
npm run build                    # ou npm run dev pendant le développement
php artisan serve --port=8001    # http://localhost:8001
```

Le premier compte se crée dans `backend/` : `php artisan express:admin chef@example.ci Tano Yves`.

Dans `backend/.env`, `TRUSTED_PROXIES` doit contenir l'adresse de ce serveur (`127.0.0.1` en local). Sans cela, le journal enregistre l'adresse du serveur au lieu de celle de l'agent.

## Vérifier

```sh
php artisan test
npm run types
vendor/bin/pint --test
```

## Organisation

| Rôle | Emplacement |
|---|---|
| Écrans | `resources/js/pages/` |
| Cadre des pages et menu | `resources/js/layouts/` |
| Boutons, champs, fenêtres | `resources/js/components/` |
| Couleurs (celles de l'application mobile) | `resources/css/app.css` |
| Appels à l'API et traitement des erreurs | `app/Services/ExpressApi.php` |
| Routes | `routes/web.php` |

Pour ajouter un écran : une route, une méthode de contrôleur qui appelle `ExpressApi`, une page React, puis une ligne dans le menu (`app-layout.tsx`) avec la permission demandée.

## À savoir

- Le jeton de l'API reste dans la session chiffrée du serveur : il n'est jamais envoyé au navigateur.
- Chaque page relit le compte de l'agent : un droit retiré a un effet immédiat.
- Afficher la photo d'un document inscrit son ouverture au journal. Elle n'est donc chargée qu'au clic, sans vignette dans la liste.

## Avant la mise en ligne

- `APP_ENV=production`, `APP_DEBUG=false`, HTTPS et `SESSION_SECURE_COOKIE=true`.
- Renseigner `API_URL`, et `TRUSTED_PROXIES` s'il y a un proxy devant le back-office.
- Avec plusieurs serveurs, remplacer `SESSION_DRIVER=file` par une session partagée (Redis).
