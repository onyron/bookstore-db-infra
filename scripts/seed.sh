#!/bin/bash
set -euo pipefail

if [ "${APP_ENV}" = "prod" ]; then
  exit 0
fi

export PGPASSWORD="${POSTGRES_PASSWORD}"
DB_HOST="${DB_HOST:-postgres}"
DB_PORT="${DB_PORT:-5432}"
DB_URL="postgresql://$POSTGRES_USER:$POSTGRES_PASSWORD@${DB_HOST}:${DB_PORT}/$POSTGRES_DB"
SEEDS_DIR="/liquibase/seeds"
TARGET_VERSION="${MIGRATION_VERSION:-}"

if [ -z "$TARGET_VERSION" ]; then
  TARGET_VERSION=$(find "$SEEDS_DIR" -maxdepth 1 -type f -name 'v.*.sql' -printf '%f\n' | sed 's/\.sql$//' | sort -V | tail -n 1)
fi

if [ ! -f "$SEEDS_DIR/$TARGET_VERSION.sql" ]; then
  echo "Unknown seed version: $TARGET_VERSION"
  exit 1
fi

psql "$DB_URL" -v ON_ERROR_STOP=1 -v faker_locale="$FAKER_LOCALE" -f "$SEEDS_DIR/000_faker.sql"

find "$SEEDS_DIR" -maxdepth 1 -type f -name 'v.*.sql' -printf '%f\n' | sort -V | while read -r file; do
  version="${file%.sql}"
  psql "$DB_URL" -v ON_ERROR_STOP=1 -v seed_count="$SEED_COUNT" -f "$SEEDS_DIR/$file"
  [ "$version" = "$TARGET_VERSION" ] && break
done
