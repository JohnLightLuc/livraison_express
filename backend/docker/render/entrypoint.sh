#!/bin/sh
set -e
cd /var/www/html

as_www() { setpriv --reuid=www-data --regid=www-data --init-groups "$@"; }

# Render fournit l'adresse publique du service
export APP_URL="${APP_URL:-$RENDER_EXTERNAL_URL}"

# Un disque persistant est monté avec root comme propriétaire
mkdir -p storage/app/private
chown www-data:www-data storage/app/private

as_www php artisan config:cache
as_www php artisan route:cache
as_www php artisan view:cache

# Apache démarre en root puis passe lui-même en www-data ; le reste tourne directement en www-data
if [ "$1" = "apache2-foreground" ]; then
    exec "$@"
fi
exec setpriv --reuid=www-data --regid=www-data --init-groups "$@"
