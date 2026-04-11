#!/bin/sh
set -e

# If we are in production, run optimization commands
if [ "$APP_ENV" = "production" ]; then
    echo "Running production optimizations..."
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    php artisan event:cache
fi

# Execute the CMD from the Dockerfile or docker-compose
exec "$@"
