FROM php:8.4-fpm-alpine AS base
RUN set -eux; \
    apk add --no-cache icu-dev oniguruma-dev libzip-dev git curl bash; \
    docker-php-ext-configure intl; \
    docker-php-ext-install -j"$(nproc)" intl mbstring zip opcache
WORKDIR /var/www/html

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY docker/php/conf.d/opcache.ini /usr/local/etc/php/conf.d/opcache.ini

FROM base AS dev

RUN apk add --no-cache $PHPIZE_DEPS linux-headers; \
    pecl install xdebug \
    && docker-php-ext-enable xdebug; \
    apk del --no-network $PHPIZE_DEPS
COPY docker/php/conf.d/dev.ini /usr/local/etc/php/conf.d/dev.ini

COPY composer.json symfony.lock* ./
RUN composer install --no-scripts --no-progress --prefer-dist

COPY . .

RUN addgroup -g 1000 app && adduser -D -G app -u 1000 app \
 && chown -R app:app /var/www/html
USER app

CMD ["php-fpm"]

FROM base AS prod
ENV APP_ENV=prod

COPY composer.json symfony.lock* ./
RUN composer install --no-dev --no-scripts --no-progress --prefer-dist --classmap-authoritative

COPY . .

RUN php bin/console cache:clear --no-warmup && php bin/console cache:warmup

RUN addgroup -g 1000 app && adduser -D -G app -u 1000 app \
 && chown -R app:app var public
USER app

CMD ["php-fpm"]
