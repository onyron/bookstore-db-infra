--liquibase formatted sql

--changeset onironn:23
CREATE INDEX idx_books_year_price
ON books (publication_year, price DESC)
INCLUDE (book_id, name, category_id);
--rollback drop index idx_books_year_price;

--changeset onironn:24
CREATE INDEX idx_orders_status_date
ON orders (status, order_date DESC)
INCLUDE (order_id, order_number, client_id, shop_id);
--rollback drop index idx_orders_status_date;

--changeset onironn:25
CREATE INDEX idx_price_histories_book_date
ON book_price_histories (book_id, date DESC, book_price_history_id DESC)
INCLUDE (price);
--rollback drop index idx_price_histories_book_date;

--changeset onironn:26
CREATE INDEX idx_shop_stocks_low_qty
ON shop_stocks (shop_id, book_qty, book_id)
WHERE book_qty <= 20;
--rollback drop index idx_shop_stocks_low_qty;

--changeset onironn:27
CREATE INDEX idx_reviews_type_date
ON reviews (type, date DESC)
INCLUDE (review_id, client_id, book_id);
--rollback drop index idx_reviews_type_date;