# API Express. La même image sert à l'API (Apache), au worker, à Reverb et à la tâche quotidienne :
# seule la commande change (voir ../render.yaml).
FROM composer:2 AS vendor
WORKDIR /app
COPY . .
RUN composer install --no-dev --no-interaction --no-progress --prefer-dist --optimize-autoloader --ignore-platform-reqs

FROM php:8.3-apache
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq-dev \
    && docker-php-ext-install -j"$(nproc)" pdo_pgsql pcntl opcache \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite

COPY docker/render/php.ini /usr/local/etc/php/conf.d/express.ini
COPY docker/render/apache.conf /etc/apache2/sites-available/000-default.conf
COPY docker/render/ports.conf /etc/apache2/ports.conf
COPY docker/render/entrypoint.sh /usr/local/bin/express-entrypoint

WORKDIR /var/www/html
COPY --from=vendor --chown=www-data:www-data /app ./
RUN chmod +x /usr/local/bin/express-entrypoint docker/render/daily.sh

ENV PORT=10000
EXPOSE 10000
ENTRYPOINT ["express-entrypoint"]
CMD ["apache2-foreground"]
