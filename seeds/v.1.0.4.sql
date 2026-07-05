INSERT INTO reviews (review_id, client_id, book_id, description, date, type)
SELECT
  i,
  1 + ((i - 1) % GREATEST(1, 5 * :seed_count)),
  1 + ((i - 1) % GREATEST(1, 10 * :seed_count)),
  faker.text(),
  TIMESTAMP '2025-01-01 10:00:00' + ((i % 90) * INTERVAL '1 day'),
  i % 3
FROM generate_series(1, 8 * :seed_count) AS s(i)
ON CONFLICT (review_id) DO UPDATE SET
  client_id = EXCLUDED.client_id,
  book_id = EXCLUDED.book_id,
  description = EXCLUDED.description,
  date = EXCLUDED.date,
  type = EXCLUDED.type;

INSERT INTO orders (order_id, client_id, order_number, order_date, due_date, shop_id, status)
SELECT
  i,
  1 + ((i - 1) % GREATEST(1, 5 * :seed_count)),
  'ORD' || i,
  TIMESTAMP '2025-02-01 10:00:00' + ((i % 30) * INTERVAL '1 day'),
  TIMESTAMP '2025-02-08 10:00:00' + ((i % 30) * INTERVAL '1 day'),
  1 + ((i - 1) % GREATEST(2, :seed_count)),
  i % 4
FROM generate_series(1, 20 * :seed_count) AS s(i)
ON CONFLICT (order_id) DO UPDATE SET
  client_id = EXCLUDED.client_id,
  order_number = EXCLUDED.order_number,
  order_date = EXCLUDED.order_date,
  due_date = EXCLUDED.due_date,
  shop_id = EXCLUDED.shop_id,
  status = EXCLUDED.status;

INSERT INTO order_details (order_detail_id, order_id, book_id, book_qty, price)
SELECT
  i,
  i,
  1 + ((i - 1) % GREATEST(1, 10 * :seed_count)),
  1 + (i % 3),
  300 + ((i - 1) % 20) * 25
FROM generate_series(1, 20 * :seed_count) AS s(i)
ON CONFLICT (order_detail_id) DO UPDATE SET
  order_id = EXCLUDED.order_id,
  book_id = EXCLUDED.book_id,
  book_qty = EXCLUDED.book_qty,
  price = EXCLUDED.price;

INSERT INTO book_price_histories (book_price_history_id, book_id, price, date)
SELECT
  i,
  1 + ((i - 1) % GREATEST(1, 10 * :seed_count)),
  300 + ((i - 1) % 20) * 25,
  (DATE '2025-01-01' + ((i % 100) * INTERVAL '1 day'))::date
FROM generate_series(1, 20 * :seed_count) AS s(i)
ON CONFLICT (book_price_history_id) DO UPDATE SET
  book_id = EXCLUDED.book_id,
  price = EXCLUDED.price,
  date = EXCLUDED.date;

INSERT INTO baskets (basket_id, client_id)
SELECT i, 1 + ((i - 1) % GREATEST(1, 5 * :seed_count))
FROM generate_series(1, 5 * :seed_count) AS s(i)
ON CONFLICT (basket_id) DO UPDATE SET client_id = EXCLUDED.client_id;

INSERT INTO books_in_basket (books_in_basket_id, basket_id, book_id, book_qty)
SELECT
  i,
  1 + ((i - 1) % GREATEST(1, 5 * :seed_count)),
  1 + ((i - 1) % GREATEST(1, 10 * :seed_count)),
  1 + (i % 5)
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (books_in_basket_id) DO UPDATE SET
  basket_id = EXCLUDED.basket_id,
  book_id = EXCLUDED.book_id,
  book_qty = EXCLUDED.book_qty;

INSERT INTO shop_stocks (shop_stocks_id, shop_id, book_id, book_qty)
SELECT
  i,
  1 + ((i - 1) % GREATEST(2, :seed_count)),
  1 + ((i - 1) % GREATEST(1, 10 * :seed_count)),
  10 + (i % 50)
FROM generate_series(1, 20 * :seed_count) AS s(i)
ON CONFLICT (shop_stocks_id) DO UPDATE SET
  shop_id = EXCLUDED.shop_id,
  book_id = EXCLUDED.book_id,
  book_qty = EXCLUDED.book_qty;
