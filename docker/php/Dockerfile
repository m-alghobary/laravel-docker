# Stage 1: Base image with common system dependencies and PHP extensions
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

# Install PHP extensions
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip opcache

# Configure OpCache for production
RUN { \
    echo 'opcache.memory_consumption=256'; \
    echo 'opcache.interned_strings_buffer=16'; \
    echo 'opcache.max_accelerated_files=20000'; \
    echo 'opcache.validate_timestamps=0'; \
    echo 'opcache.fast_shutdown=1'; \
    } > /usr/local/etc/php/conf.d/docker-php-ext-opcache.ini

# Copy custom php.ini settings
COPY php.ini /usr/local/etc/php/conf.d/custom.ini

# Install Redis extensionRUN pecl install redis && docker-php-ext-enable redis
RUN pecl install redis && docker-php-ext-enable redis

WORKDIR /var/www

# Copy the entrypoint script and fix line endings
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint
RUN chmod +x /usr/local/bin/docker-entrypoint && \
    sed -i 's/\r$//' /usr/local/bin/docker-entrypoint

ENTRYPOINT ["/usr/local/bin/docker-entrypoint"]
CMD ["php-fpm"]

# Stage 2: Composer dependencies (Production only)
FROM base as vendor
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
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
# We need composer here to run dump-autoload
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy application code first
COPY app/ .
# Copy PHP dependencies from vendor stage
COPY --from=vendor /var/www/vendor ./vendor
# Copy built assets from frontend stage
COPY --from=frontend /app/public/build ./public/build

# Final autoloader optimization
RUN composer dump-autoload --optimize --no-dev --classmap-authoritative

# Set permissions for Laravel
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache
USER www-data

# Stage 5: Development image
FROM base as development
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
