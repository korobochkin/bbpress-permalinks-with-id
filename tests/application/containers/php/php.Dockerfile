FROM php:8.6.1-cli-alpine AS php-base

SHELL ["/bin/sh", "-euo", "pipefail", "-c"]

# oniguruma-dev - required by "docker-php-ext-install mbstring"
RUN \
    --mount=type=cache,target=/var/cache/apk,sharing=locked \
    apk update --progress=no \
    && apk upgrade --progress=no \
    && apk add --progress=no make oniguruma-dev

ARG UID
ARG GID

RUN \
   addgroup -g $GID php \
   && adduser -u $UID -G php -D -s /bin/sh php

RUN \
   docker-php-ext-install mbstring

USER $UID:$GID

WORKDIR /home/php/app

FROM php-base AS php-base-with-composer

USER root

RUN \
    --mount=type=cache,target=/var/cache/apk,sharing=locked \
    apk add --progress=no unzip

COPY --from=composer/composer:2.11-bin --chmod=0555 /composer /usr/bin/composer

FROM php-base-with-composer AS dependencies

USER $UID:$GID

RUN \
    --mount=type=bind,source=tests,destination=./tests \
    --mount=type=bind,source=composer.json,destination=./composer.json \
    --mount=type=bind,source=composer.lock,destination=./composer.lock \
    --mount=type=bind,source=Makefile,destination=./Makefile \
    --mount=type=cache,id=composer,mode=0755,uid=$UID,gid=$GID,destination=/home/php/.composer \
    make vendor

FROM php-base AS tests-runner

ENTRYPOINT ["make", "run_tests"]

COPY --from=dependencies /home/php/app/vendor /home/php/app/vendor

FROM php-base-with-composer AS develop

RUN \
    --mount=type=cache,target=/var/cache/apk,sharing=locked \
    --mount=type=bind,from=ghcr.io/php/pie:bin,source=/pie,target=/usr/local/bin/pie \
    apk add --progress=no autoconf build-base linux-headers strace \
    && pie install --no-cache xdebug/xdebug:^3.6@dev

USER $UID:$GID
