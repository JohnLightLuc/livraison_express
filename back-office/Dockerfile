# Back-office Express : écrans compilés par Vite, servis par Apache et PHP.
FROM composer:2 AS vendor
WORKDIR /app
COPY . .
RUN composer install --no-dev --no-interaction --no-progress --prefer-dist --optimize-autoloader --ignore-platform-reqs

FROM node:22-slim AS assets
WORKDIR /app
COPY package.json package-lock.json .npmrc ./
RUN npm ci
COPY --from=vendor /app ./
RUN npm run build

FROM php:8.3-apache
RUN docker-php-ext-install opcache && a2enmod rewrite

COPY docker/render/php.ini /usr/local/etc/php/conf.d/express.ini
COPY docker/render/apache.conf /etc/apache2/sites-available/000-default.conf
COPY docker/render/ports.conf /etc/apache2/ports.conf
COPY docker/render/entrypoint.sh /usr/local/bin/express-entrypoint
RUN chmod +x /usr/local/bin/express-entrypoint

WORKDIR /var/www/html
COPY --from=vendor --chown=www-data:www-data /app ./
COPY --from=assets --chown=www-data:www-data /app/public/build ./public/build

ENV PORT=10000
EXPOSE 10000
ENTRYPOINT ["express-entrypoint"]
CMD ["apache2-foreground"]
