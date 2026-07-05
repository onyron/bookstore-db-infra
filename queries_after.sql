-- name: books_by_publication_year
SELECT
  b.book_id,
  b.name,
  b.price,
  b.publication_year
FROM books b
WHERE b.publication_year = 2024
ORDER BY b.price DESC
LIMIT 100;

-- name: latest_orders_by_status
SELECT
  o.order_id,
  o.order_number,
  o.order_date,
  o.status,
  o.client_id,
  s.address
FROM orders o
JOIN shops s ON s.shop_id = o.shop_id
WHERE o.status = 2
ORDER BY o.order_date DESC
LIMIT 100;

-- name: top_books_by_revenue
SELECT
  mv.book_id,
  b.name,
  mv.total_qty,
  mv.total_revenue
FROM book_sales_mv mv
JOIN books b ON b.book_id = mv.book_id
ORDER BY mv.total_revenue DESC
LIMIT 20;

-- name: latest_price_by_book
SELECT DISTINCT ON (bph.book_id)
  bph.book_id,
  bph.price,
  bph.date
FROM book_price_histories bph
ORDER BY bph.book_id, bph.date DESC, bph.book_price_history_id DESC
LIMIT 100;

-- name: low_stock_books
SELECT
  ss.shop_id,
  ss.book_id,
  ss.book_qty
FROM shop_stocks ss
WHERE ss.book_qty <= 20
ORDER BY ss.shop_id, ss.book_qty ASC, ss.book_id
LIMIT 100;

-- name: recent_reviews_by_type
SELECT
  r.review_id,
  r.date,
  r.type,
  b.book_id,
  b.name,
  c.client_id,
  c.first_name,
  c.last_name
FROM reviews r
JOIN books b ON b.book_id = r.book_id
JOIN clients c ON c.client_id = r.client_id
WHERE r.type = 1
  AND r.date >= TIMESTAMP '2025-02-15 00:00:00'
ORDER BY r.date DESC
LIMIT 100;