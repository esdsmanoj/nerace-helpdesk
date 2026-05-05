FROM php:7.4-apache
 
RUN apt-get update -y && apt-get install  -y \
        vim \
        apt-utils \
        build-essential \
        libexif-dev \
        default-libmysqlclient-dev \
        libpq-dev \
        zlib1g-dev \
        libzip-dev \
        libgettextpo-dev \
        libpng-dev \
        build-essential \
        libssl-dev \
        zlib1g-dev \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        libtidy-dev \
        libxslt-dev \
        libicu-dev \
        calendar \
        libbz2-dev
 
#installed module then docker install  
RUN pecl install mongodb-1.11.1 && docker-php-ext-enable mongodb
RUN apt-get update && apt-get install -y  libssl-dev 
RUN apt-get update && apt-get install -y libicu-dev libfreetype6-dev libjpeg62-turbo-dev libpng-dev libc-client-dev libkrb5-dev libonig-dev 
RUN docker-php-ext-configure intl && docker-php-ext-configure imap --with-kerberos --with-imap-ssl && docker-php-ext-install -j$(nproc) intl fileinfo iconv imap mbstring && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-install sockets bcmath pdo pdo_pgsql pgsql zip gettext gd sysvsem sysvshm sysvmsg shmop tidy xsl intl pcntl bz2 pdo_mysql
RUN  docker-php-ext-configure intl && docker-php-ext-install intl
RUN docker-php-ext-configure pgsql -with-pgsql=/usr/local/pgsql
RUN  docker-php-ext-install mysqli

# Enable Apache mod_rewrite
RUN a2enmod rewrite
 
# Copy the application code to the container
COPY . /var/www/html
 
# Set permissions for the web directory
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html
 
# Expose port 80
EXPOSE 80
 
# Start Apache in the foreground
CMD ["apache2-foreground"]
 