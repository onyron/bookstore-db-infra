--liquibase formatted sql

--changeset onironn:28
CREATE MATERIALIZED VIEW book_sales_mv AS
SELECT
  od.book_id,
  SUM(od.book_qty) AS total_qty,
  SUM(od.book_qty * od.price) AS total_revenue
FROM order_details od
GROUP BY od.book_id
WITH NO DATA;
--rollback drop materialized view book_sales_mv;

--changeset onironn:29
CREATE UNIQUE INDEX idx_book_sales_mv_book
ON book_sales_mv (book_id);
--rollback drop index idx_book_sales_mv_book;

--changeset onironn:30
CREATE INDEX idx_book_sales_mv_revenue
ON book_sales_mv (total_revenue DESC)
INCLUDE (book_id, total_qty);
--rollback drop index idx_book_sales_mv_revenue;