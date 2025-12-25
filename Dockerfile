FROM php:8.2-apache

# Enable rewrite
RUN a2enmod rewrite

# Install dependencies
RUN apt-get update && apt-get install -y \
    git unzip libzip-dev \
    libpng-dev libjpeg-dev libfreetype6-dev \
    && docker-php-ext-install pdo pdo_mysql zip gd

# Workdir
WORKDIR /var/www/html

# Copy source
COPY . .

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN composer install --no-dev --optimize-autoloader

# Apache DocumentRoot → public
RUN sed -i 's|/var/www/html|/var/www/html/public|g' \
    /etc/apache2/sites-available/000-default.conf

# Permissions
RUN chown -R www-data:www-data storage bootstrap/cache

# 🚨 QUAN TRỌNG: KHÔNG hardcode PORT
# Apache sẽ đọc PORT lúc runtime
RUN echo 'Listen ${PORT}' > /etc/apache2/ports.conf

# Expose (Render chỉ scan, không map)
EXPOSE 10000

# Start Apache
CMD ["sh", "-c", "apache2ctl -D FOREGROUND"]