FROM php:8.6-cli-bookworm

# Build dependencies for the PHP extensions below, plus a few handy tools
RUN apt-get update && apt-get install -y --no-install-recommends \
        nano \
        wget \
        libfreetype-dev \
        libicu-dev \
        libjpeg62-turbo-dev \
        libonig-dev \
        libpng-dev \
        libzip-dev \
    && rm -rf /var/lib/apt/lists/*

# opcache and fileinfo are already compiled into the official image
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" exif gd intl mbstring zip

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# wkhtmltopdf renders the PDF. The project is archived: 0.12.6.1-3 is its last release
# and bookworm the newest Debian it is packaged for, so keep the base image on bookworm.
RUN curl -fsSL -o /tmp/wkhtmltox.deb "https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6.1-3/wkhtmltox_0.12.6.1-3.bookworm_$(dpkg --print-architecture).deb" \
    && apt-get update \
    && apt-get install -y /tmp/wkhtmltox.deb \
    && rm -rf /tmp/wkhtmltox.deb /var/lib/apt/lists/*

WORKDIR /var/www/html/
