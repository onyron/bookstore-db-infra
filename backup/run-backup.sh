#!/usr/bin/env bash
set -Eeuo pipefail

log() {
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] $*"
}

DB_HOST="${DB_HOST:-postgres}"
DB_PORT="${DB_PORT:-5432}"

export PGPASSWORD="${POSTGRES_PASSWORD}"

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
filename="${POSTGRES_DB}_${timestamp}.dump"
tmp_file="/tmp/${filename}"
bucket_path="minio/${BUCKET_BACKUP_NAME}"

mc alias set minio "${MINIO_ENDPOINT}" "${MINIO_BACKUP_USER}" "${MINIO_BACKUP_PASSWORD}" >/dev/null

log "starting backup ${filename}"

pg_dump -h "${DB_HOST}" -p "${DB_PORT}" -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" -Fc -f "${tmp_file}"

size_bytes="$(wc -c < "${tmp_file}" | tr -d ' ')"

mc cp "${tmp_file}" "${bucket_path}/${filename}"

success_ts="$(date +%s)"

cat > /metrics/backup.prom <<EOF
# HELP backup_last_success_timestamp_seconds Unix timestamp of the last successful backup
# TYPE backup_last_success_timestamp_seconds gauge
backup_last_success_timestamp_seconds ${success_ts}
# HELP backup_last_size_bytes Size of the last successful backup in bytes
# TYPE backup_last_size_bytes gauge
backup_last_size_bytes ${size_bytes}
EOF

mapfile -t backups < <(mc find "${bucket_path}" --name "*.dump" | sort)
total="${#backups[@]}"

if (( total > BACKUP_RETENTION_COUNT )); then
  delete_count=$(( total - BACKUP_RETENTION_COUNT ))
  for (( i=0; i<delete_count; i++ )); do
    mc rm "${backups[$i]}"
  done
fi

rm -f "${tmp_file}"

log "backup completed ${filename}"