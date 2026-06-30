FROM node:16 AS frontend

WORKDIR /app

COPY ./src/package.json ./src/package-lock.json ./

RUN npm install

COPY ./src/ ./

RUN npm run production


FROM php:8.1-fpm

WORKDIR /var/www/html

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    libzip-dev \
    libonig-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    && docker-php-ext-install pdo_mysql zip mbstring dom curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY ./src/ /var/www/html/

COPY --from=frontend /app/public/js /var/www/html/public/js
COPY --from=frontend /app/public/css /var/www/html/public/css
COPY --from=frontend /app/public/mix-manifest.json /var/www/html/public/mix-manifest.json

RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader

RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

CMD ["php-fpm"]