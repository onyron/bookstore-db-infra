CREATE DATABASE IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS analytics.orders_kafka
(
    raw String
)
ENGINE = Kafka
SETTINGS
    kafka_broker_list = 'kafka:9092',
    kafka_topic_list = 'bookstore.public.orders',
    kafka_group_name = 'pbd_orders_clickhouse',
    kafka_format = 'JSONAsString',
    kafka_num_consumers = 1,
    kafka_skip_broken_messages = 100;

CREATE TABLE IF NOT EXISTS analytics.orders_cdc
(
    order_id UInt32,
    client_id UInt32,
    order_number String,
    order_date DateTime64(3, 'UTC'),
    due_date DateTime64(3, 'UTC'),
    shop_id UInt32,
    status Int16,
    status_name LowCardinality(String),
    op LowCardinality(String),
    deleted UInt8,
    version UInt64,
    ingested_at DateTime DEFAULT now()
)
ENGINE = ReplacingMergeTree(version)
ORDER BY order_id;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.orders_kafka_mv
TO analytics.orders_cdc
AS
WITH
    JSONExtractString(raw, 'op') AS op,
    if(op = 'd', JSONExtractRaw(raw, 'before'), JSONExtractRaw(raw, 'after')) AS row,
    toUInt64(JSONExtractUInt(raw, 'ts_ms')) AS version,
    toInt16(JSONExtractInt(row, 'status')) AS status
SELECT
    JSONExtractUInt(row, 'order_id') AS order_id,
    JSONExtractUInt(row, 'client_id') AS client_id,
    JSONExtractString(row, 'order_number') AS order_number,
    fromUnixTimestamp64Milli(JSONExtractInt(row, 'order_date')) AS order_date,
    fromUnixTimestamp64Milli(JSONExtractInt(row, 'due_date')) AS due_date,
    JSONExtractUInt(row, 'shop_id') AS shop_id,
    status,
    multiIf(status = 0, 'created', status = 1, 'processing', status = 2, 'ready', status = 3, 'completed', 'unknown') AS status_name,
    op,
    if(op = 'd', 1, 0) AS deleted,
    version,
    now() AS ingested_at
FROM analytics.orders_kafka
WHERE op IN ('r', 'c', 'u', 'd');

CREATE VIEW IF NOT EXISTS analytics.orders_current
AS
SELECT
    order_id,
    client_id,
    order_number,
    order_date,
    due_date,
    shop_id,
    status,
    status_name,
    op,
    deleted,
    version,
    ingested_at
FROM analytics.orders_cdc FINAL
WHERE deleted = 0;

CREATE USER IF NOT EXISTS metabase IDENTIFIED WITH plaintext_password BY 'metabase_password';

GRANT SELECT ON analytics.orders_cdc TO metabase;
GRANT SELECT ON analytics.orders_current TO metabase;