#!/bin/sh
set -e

CONNECT_URL="${CONNECT_URL:-http://localhost:8083}"
CONNECTOR_NAME="${DEBEZIUM_CONNECTOR_NAME:-postgres-connector}"

while ! curl -fsS "$CONNECT_URL/connectors" >/dev/null; do
  sleep 2
done

envsubst < connect/connector.config.json > /tmp/connector.config.json

curl -fsS -X PUT -H "Content-Type: application/json" --data @/tmp/connector.config.json "$CONNECT_URL/connectors/$CONNECTOR_NAME/config"