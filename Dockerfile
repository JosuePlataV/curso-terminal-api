# Etapa 1: Usa una imagen oficial de PHP con FPM en la versión Alpine
FROM php:8.2-fpm-alpine

# Instala las dependencias del sistema y extensiones de PHP.
# Se usa 'apk add' para Alpine y se combinan los comandos en una sola capa.
# El paquete 'oniguruma-dev' reemplaza a 'libonig-dev'.
RUN apk update && apk add --no-cache \
    git \
    zip \
    unzip \
    oniguruma-dev \
    libxml2-dev \
    libzip-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    libwebp-dev \
    curl \
    # Instala las extensiones de PHP.
    && docker-php-ext-install -j$(nproc) \
        gd \
        pdo_mysql \
        mbstring \
        exif \
        zip \
    && rm -rf /var/cache/apk/*

# Instala Composer globalmente desde una imagen separada para optimizar la capa.
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Define el directorio de trabajo para todas las operaciones.
WORKDIR /var/www/html

# Copia los archivos de configuración de Composer primero para optimizar la caché de Docker.
COPY composer.json composer.lock ./

# Copia el resto del proyecto al contenedor.
COPY . .

# Instala las dependencias de Composer, incluyendo las de desarrollo.
RUN composer install --no-autoloader

# Ajusta los permisos de la carpeta del proyecto.
RUN chown -R www-data:www-data /var/www/html

# Expone el puerto 9000, que es el puerto por defecto de PHP-FPM.
EXPOSE 9000
