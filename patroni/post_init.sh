#!/usr/bin/env bash
set -Eeuo pipefail

dsn="$1"

: "${POSTGRES_DB:?}"
: "${POSTGRES_TEST_DB:?}"
: "${METRICS_POSTGRES_USER:?}"
: "${METRICS_POSTGRES_PASSWORD:?}"
: "${DEBEZIUM_USER:?}"
: "${DEBEZIUM_PASSWORD:?}"
: "${METABASE_DB:?}"
: "${METABASE_USER:?}"
: "${METABASE_PASSWORD:?}"

ensure_database() {
  local db_name="$1"
  local db_owner="$2"
  local dump_path="/opt/patroni/metabase_backup.dump"

  if ! psql "$dsn" -tAc "SELECT 1 FROM pg_database WHERE datname='${db_name}'" | grep -q 1; then
    psql "$dsn" -v ON_ERROR_STOP=1 -c "CREATE DATABASE \"${db_name}\" OWNER \"${db_owner}\""
    
    if [ "${db_name}" = "${METABASE_DB}" ] && [ -f "$dump_path" ]; then
      local restore_dsn="${dsn/dbname=postgres/dbname=${db_name}}"
      pg_restore -d "$restore_dsn" "$dump_path" || true
    fi
  fi
}

psql "$dsn" -v ON_ERROR_STOP=1 <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${METRICS_POSTGRES_USER}') THEN
    EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', '${METRICS_POSTGRES_USER}', '${METRICS_POSTGRES_PASSWORD}');
  ELSE
    EXECUTE format('ALTER ROLE %I LOGIN PASSWORD %L', '${METRICS_POSTGRES_USER}', '${METRICS_POSTGRES_PASSWORD}');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${DEBEZIUM_USER}') THEN
    EXECUTE format('CREATE ROLE %I LOGIN REPLICATION PASSWORD %L', '${DEBEZIUM_USER}', '${DEBEZIUM_PASSWORD}');
  ELSE
    EXECUTE format('ALTER ROLE %I LOGIN REPLICATION PASSWORD %L', '${DEBEZIUM_USER}', '${DEBEZIUM_PASSWORD}');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${METABASE_USER}') THEN
    EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', '${METABASE_USER}', '${METABASE_PASSWORD}');
  ELSE
    EXECUTE format('ALTER ROLE %I LOGIN PASSWORD %L', '${METABASE_USER}', '${METABASE_PASSWORD}');
  END IF;
END
\$\$;

GRANT pg_monitor TO "${METRICS_POSTGRES_USER}";
SQL

ensure_database "${POSTGRES_DB}" "${POSTGRES_USER}"
ensure_database "${POSTGRES_TEST_DB}" "${POSTGRES_USER}"
ensure_database "${METABASE_DB}" "${METABASE_USER}"