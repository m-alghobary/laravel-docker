FROM php:8.4-fpm as base

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install PHP extensions (including opcache for production performance)
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip opcache
RUN pecl install redis && docker-php-ext-enable redis
WORKDIR /var/www

# Stage 2: Composer dependencies (Production only)
FROM base as vendor
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
# We copy the app directory because composer files are inside it
COPY app/composer.json app/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction

# Stage 3: Frontend assets
FROM node:22-alpine as frontend
WORKDIR /app
COPY app/package.json app/package-lock.json ./
RUN npm install
COPY app/ .
RUN npm run build

# Stage 4: Production image
FROM base as production

# Copy application code, vendor files, and frontend assets
COPY app/ .
COPY --from=vendor /var/www/vendor ./vendor
COPY --from=frontend /app/public/build ./public/build

# Final autoloader optimization
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
RUN composer dump-autoload --optimize --no-dev --classmap-authoritative

# Set permissions for Laravel
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache
USER www-data

# Stage 5: Development image
FROM base as development
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
