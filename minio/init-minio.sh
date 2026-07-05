#!/usr/bin/env sh
set -eu

until mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null 2>&1; do
  sleep 2
done

mc mb --ignore-existing "local/${BUCKET_BACKUP_NAME}"

cat > /tmp/backup-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket",
        "s3:GetBucketLocation"
      ],
      "Resource": [
        "arn:aws:s3:::${BUCKET_BACKUP_NAME}"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:AbortMultipartUpload",
        "s3:ListMultipartUploadParts"
      ],
      "Resource": [
        "arn:aws:s3:::${BUCKET_BACKUP_NAME}/*"
      ]
    }
  ]
}
EOF

mc admin user add local "$MINIO_BACKUP_USER" "$MINIO_BACKUP_PASSWORD" >/dev/null 2>&1 || true
mc admin policy create local backup-writer /tmp/backup-policy.json >/dev/null 2>&1 || true
mc admin policy attach local backup-writer --user "$MINIO_BACKUP_USER" >/dev/null 2>&1 || true