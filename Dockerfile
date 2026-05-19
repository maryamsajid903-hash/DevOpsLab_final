# Step 1: Base image built with PHP and Apache
FROM php:8.2-apache

# Step 2: Install system dependencies and PHP extensions required for Laravel & SQLite
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    git \
    curl \
    sqlite3 \
    libsqlite3-dev

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd

# Step 3: Enable Apache mod_rewrite for Laravel routing
RUN a2enmod rewrite

# Step 4: Set Apache Document Root to Laravel's public folder
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf

# Step 5: Install Composer inside the container
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Step 6: Copy existing application directory contents
WORKDIR /var/www/html
COPY . /var/www/html

# Step 7: Install Laravel dependencies
RUN composer install --no-interaction --optimize-autoloader --no-dev

# Step 8: RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache /var/www/html/database
RUN chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache /var/www/html/database

# Step 9: Expose port 80
EXPOSE 80

# Step 10:CMD cp .env.example .env && \
    # Step 10: Run the startup commands using a single CMD entry
CMD cp .env.example .env && \
    touch database/database.sqlite && \
    chown -R www-data:www-data database/database.sqlite && \
    chmod 664 database/database.sqlite && \
    chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache && \
    chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache && \
    php artisan key:generate && \
    php artisan migrate --force && \
    apache2-foreground