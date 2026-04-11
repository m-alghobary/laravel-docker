# This ARG allows us to pass the PHP image name dynamically
ARG PHP_IMAGE=laravel-app-prod

# We use the PHP production image as a temporary 'assets' stage
FROM ${PHP_IMAGE} as assets

# Final Nginx image
FROM nginx:alpine

# Copy the custom configuration
COPY default.conf /etc/nginx/conf.d/default.conf

# Copy the static assets from the PHP image
COPY --from=assets /var/www/public /var/www/public

# Set permissions
RUN chown -R nginx:nginx /var/www/public
