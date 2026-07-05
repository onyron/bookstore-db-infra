#!/bin/bash
set -euo pipefail

lpm add postgresql --global >/dev/null 2>&1 || true

export PGPASSWORD="${POSTGRES_PASSWORD}"
DB_HOST="${DB_HOST:-postgres}"
DB_PORT="${DB_PORT:-5432}"

MIGRATIONS_DIR="/liquibase/migrations"
SEEDS_DIR="/liquibase/seeds"
SEQWALL_DIR="/tmp/seqwall-migrations"
ROOT_CHANGELOG_DIR="/liquibase"
ROOT_CHANGELOG_FILE="changelog.yml"
TARGET_VERSION="${MIGRATION_VERSION:-}"

collect_versions() {
  find "$SEEDS_DIR" -maxdepth 1 -type f -name 'v.*.sql' -printf '%f\n' \
    | sed 's/\.sql$//' \
    | sort -V
}

collect_migrations() {
  find "$MIGRATIONS_DIR" -maxdepth 1 -type f -name '*.sql' -printf '%f\n' | sort
}

generate_changelog() {
  local output_file="$1"
  local source_dir="$2"

  printf 'databaseChangeLog:\n' > "$output_file"
  find "$source_dir" -maxdepth 1 -type f -name '*.sql' -printf '%f\n' | sort | while read -r file; do
    printf '  - include:\n' >> "$output_file"
    printf '      file: %s\n' "$file" >> "$output_file"
    printf '      relativeToChangelogFile: true\n' >> "$output_file"
  done
}

mapfile -t versions < <(collect_versions)
mapfile -t migrations < <(collect_migrations)

if [ "${#versions[@]}" -eq 0 ]; then
  echo "No seed version files found in $SEEDS_DIR"
  exit 1
fi

if [ "${#migrations[@]}" -eq 0 ]; then
  echo "No migration files found in $MIGRATIONS_DIR"
  exit 1
fi

if [ "${#versions[@]}" -ne "${#migrations[@]}" ]; then
  echo "The number of versioned seed files must match the number of migration files"
  exit 1
fi

limit_index=$((${#migrations[@]} - 1))
if [ -n "$TARGET_VERSION" ]; then
  found=false
  for i in "${!versions[@]}"; do
    if [ "${versions[$i]}" = "$TARGET_VERSION" ]; then
      limit_index="$i"
      found=true
      break
    fi
  done

  if [ "$found" = false ]; then
    echo "Unknown MIGRATION_VERSION: $TARGET_VERSION"
    exit 1
  fi
fi

until pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$POSTGRES_USER" -d postgres >/dev/null 2>&1; do
  sleep 2
done

psql -h "$DB_HOST" -p "$DB_PORT" -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1 -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$POSTGRES_TEST_DB' AND pid <> pg_backend_pid();" >/dev/null 2>&1 || true
psql -h "$DB_HOST" -p "$DB_PORT" -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS \"$POSTGRES_TEST_DB\";"
psql -h "$DB_HOST" -p "$DB_PORT" -U "$POSTGRES_USER" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE \"$POSTGRES_TEST_DB\";"

rm -rf "$SEQWALL_DIR"
mkdir -p "$SEQWALL_DIR"

for ((i=0; i<=limit_index; i++)); do
  cp "$MIGRATIONS_DIR/${migrations[$i]}" "$SEQWALL_DIR/"
done

generate_changelog "$SEQWALL_DIR/changelog.yml" "$SEQWALL_DIR"

seqwall staircase \
  --postgres-url "postgres://$POSTGRES_USER:$POSTGRES_PASSWORD@${DB_HOST}:${DB_PORT}/$POSTGRES_TEST_DB?sslmode=disable" \
  --migrations-path "$SEQWALL_DIR" \
  --upgrade "/bin/bash /liquibase/scripts/ci-up-one.sh {current_migration}" \
  --downgrade "/bin/bash /liquibase/scripts/ci-down-one.sh {current_migration}"

if [ -n "$TARGET_VERSION" ]; then
  liquibase \
    --search-path="$SEQWALL_DIR" \
    --url="jdbc:postgresql://${DB_HOST}:${DB_PORT}/$POSTGRES_DB" \
    --username="$POSTGRES_USER" \
    --password="$POSTGRES_PASSWORD" \
    --changelog-file=changelog.yml \
    update
else
  liquibase \
    --search-path="$ROOT_CHANGELOG_DIR" \
    --url="jdbc:postgresql://${DB_HOST}:${DB_PORT}/$POSTGRES_DB" \
    --username="$POSTGRES_USER" \
    --password="$POSTGRES_PASSWORD" \
    --changelog-file="$ROOT_CHANGELOG_FILE" \
    update
fi

/liquibase/scripts/seed.sh
