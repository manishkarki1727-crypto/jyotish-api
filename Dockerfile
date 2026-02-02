# Use PHP 8.2 with Apache
FROM php:8.2-apache

# Install system dependencies including Swiss Ephemeris
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libonig-dev \
    libxml2-dev \
    swisseph \
    && docker-php-ext-install zip mbstring xml

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Enable Apache mod_rewrite
RUN a2enmod rewrite

# Set working directory
WORKDIR /var/www/html

# Copy all API code
COPY api/ .

# Install PHP dependencies
RUN composer install --no-dev --optimize-autoloader --no-interaction --ignore-platform-reqs --no-scripts

# Create var directory and set permissions
RUN mkdir -p var/cache var/log && chown -R www-data:www-data var && chmod -R 755 var

# Update Apache config
RUN sed -i 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf

# Add Apache configuration
RUN echo '<Directory /var/www/html/public>\n    AllowOverride All\n    Require all granted\n</Directory>' > /etc/apache2/conf-available/symfony.conf && a2enconf symfony

# Environment variables - use system swetest
ENV APP_ENV=prod
ENV APP_DEBUG=0
ENV SWETEST_PATH=/usr/bin/swetest

# Cloud Run port configuration
ENV PORT=8080
RUN sed -i 's/80/8080/g' /etc/apache2/sites-available/000-default.conf /etc/apache2/ports.conf

EXPOSE 8080

CMD ["apache2-foreground"]
