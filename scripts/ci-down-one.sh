#!/bin/bash
set -euo pipefail
DB_HOST="${DB_HOST:-postgres}"
DB_PORT="${DB_PORT:-5432}"

migration=$(basename "$1")
migrations_dir=$(dirname "$1")
temp_changelog="$migrations_dir/seqwall-changelog.yml"
count=$(grep -c '^--changeset ' "$1")

printf 'databaseChangeLog:\n' > "$temp_changelog"

for file in "$migrations_dir"/*.sql; do
  name=$(basename "$file")
  printf '  - include:\n' >> "$temp_changelog"
  printf '      file: %s\n' "$name" >> "$temp_changelog"
  printf '      relativeToChangelogFile: true\n' >> "$temp_changelog"
  [ "$name" = "$migration" ] && break
done

liquibase \
  --search-path="$migrations_dir" \
  --url="jdbc:postgresql://${DB_HOST}:${DB_PORT}/$POSTGRES_TEST_DB" \
  --username="$POSTGRES_USER" \
  --password="$POSTGRES_PASSWORD" \
  --changelog-file=seqwall-changelog.yml \
  rollback-count "$count"
