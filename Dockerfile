FROM php:8.3-fpm-alpine AS builder

RUN apk add --no-cache \
    bash \
    nodejs \
    npm

WORKDIR /app

# Install application and any necesary packages.

COPY ./app/package.json .
COPY ./app/package-lock.json .

RUN npm ci

COPY ./app .
COPY ./assets/frontpage-assets/shared ./assets/shared

RUN npm run minify-css

FROM builder AS css-watcher

RUN apk add --no-cache watchexec

FROM php:8.3-fpm-alpine AS development

RUN apk add --no-cache bash

WORKDIR /

COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer
COPY ./composer.json .
COPY ./composer.lock .
RUN composer install

COPY --from=builder /app /app

WORKDIR /app

COPY ./entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

COPY ./tests /tests

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm", "-F"]

FROM php:8.3-fpm-alpine AS ci

COPY --from=builder /app /app

WORKDIR /

COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer
COPY ./composer.json .
COPY ./composer.lock .
COPY ./phpunit.xml .
RUN composer install

WORKDIR /app

COPY ./php-fpm/php.ini-production /usr/local/etc/php/php.ini
COPY ./php-fpm/php-fpm.conf /usr/local/etc/php-fpm.conf
COPY ./php-fpm/www.conf /usr/local/etc/php-fpm.d/www.conf

COPY ./entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

COPY ./tests /tests

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm", "-F"]

FROM php:8.3-fpm-alpine AS production

WORKDIR /app

COPY --from=builder /app .
RUN rm -rf /app/exe /app/node_modules
COPY ./assets/frontpage-assets/files ./files

WORKDIR /
COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer
COPY ./composer.json .
COPY ./composer.lock .
RUN composer install --no-dev --optimize-autoloader

WORKDIR /app

COPY ./php-fpm/php.ini-production /usr/local/etc/php/php.ini
COPY ./php-fpm/www.conf /usr/local/etc/php-fpm.d/www.conf
COPY ./php-fpm/php-fpm.conf /usr/local/etc/php-fpm.conf

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm", "-F"]
