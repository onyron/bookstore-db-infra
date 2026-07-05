#!/usr/bin/env bash
set -Eeuo pipefail

mkdir -p /metrics

cat > /etc/backup.env <<EOF
export POSTGRES_DB='${POSTGRES_DB}'
export POSTGRES_USER='${POSTGRES_USER}'
export POSTGRES_PASSWORD='${POSTGRES_PASSWORD}'
export BUCKET_BACKUP_NAME='${BUCKET_BACKUP_NAME}'
export MINIO_ENDPOINT='${MINIO_ENDPOINT}'
export MINIO_BACKUP_USER='${MINIO_BACKUP_USER}'
export MINIO_BACKUP_PASSWORD='${MINIO_BACKUP_PASSWORD}'
export BACKUP_RETENTION_COUNT='${BACKUP_RETENTION_COUNT}'
export DB_HOST='${DB_HOST}'
export DB_PORT='${DB_PORT}'
EOF

cat > /etc/cron.d/backup-cron <<EOF
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
${BACKUP_INTERVAL} root . /etc/backup.env; /app/run-backup.sh >> /proc/1/fd/1 2>> /proc/1/fd/2
EOF

chmod 0644 /etc/cron.d/backup-cron

exec cron -f