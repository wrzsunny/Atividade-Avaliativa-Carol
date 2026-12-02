# Imagem-base: PHP 8.3 com Apache
FROM php:8.3-apache

# Extensão necessária para a aplicação conectar ao MySQL via PDO
RUN docker-php-ext-install pdo pdo_mysql

# Copia a aplicação para o diretório público do Apache
COPY site/ /var/www/html/

WORKDIR /var/www/html
EXPOSE 80
