#!/usr/bin/env bash

set -Eeuo pipefail

CONTAINER_UID=$1
CONTAINER_GID=$2

SUBUID_START=$(getsubids "${USER}" | awk '{print $3; exit}')
SUBGID_START=$(getsubids -g "${USER}" | awk '{print $3; exit}')

SUBUID_COUNT=$(getsubids "${USER}" | awk '{print $4; exit}')
SUBGID_COUNT=$(getsubids -g "${USER}" | awk '{print $4; exit}')

if [ "${SUBUID_COUNT}" -lt "${CONTAINER_UID}" ] || [ "${SUBGID_COUNT}" -lt "${CONTAINER_GID}" ]; then
  echo "Subordinate ID range too short for container IDs" >&2
  exit 1
fi

TARGET_UID=$((SUBUID_START + CONTAINER_UID - 1))
TARGET_GID=$((SUBGID_START + CONTAINER_GID - 1))

if [ ! -d tests/application/vendor/bin ]; then
  mkdir -p tests/application/vendor/bin
fi

sudo chmod \
  666 \
  tests/application/composer.json tests/application/composer.lock

find \
  development tests \
  -type f \
  -print0 \
  | \
  xargs -0 sudo chmod 666

find \
  development tests \
  -type d \
  -print0 \
  | \
  xargs -0 sudo chmod 777

find \
  tests/application/vendor/bin \
  -type f \
  -print0 \
  | \
  xargs -0 sudo chmod 777

sudo chown -R \
  "${TARGET_UID}:${TARGET_GID}" \
  development tests
