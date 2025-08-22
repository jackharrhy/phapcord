FROM php:7.4.19-apache

RUN apt-get update && apt-get install -y libsodium-dev \
    && docker-php-ext-install sodium \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY phapcord.php /var/www/html/index.php

EXPOSE 80

CMD ["apache2-foreground"]