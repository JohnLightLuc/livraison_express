#!/bin/sh
# Tâches quotidiennes, lancées par le cron de Render. À garder identiques à routes/console.php.
set -e
cd /var/www/html
php artisan express:block-expired-drivers
php artisan model:prune --model='App\Models\OtpCode'
