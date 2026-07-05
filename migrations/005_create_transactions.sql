--liquibase formatted sql

--changeset onironn:15
CREATE TABLE "reviews" (
  "review_id" integer PRIMARY KEY,
  "client_id" integer,
  "book_id" integer,
  "description" text,
  "date" timestamp,
  "type" smallint
);
--rollback drop table reviews

--changeset onironn:16
CREATE TABLE "orders" (
  "order_id" integer PRIMARY KEY,
  "client_id" integer,
  "order_number" text,
  "order_date" timestamp,
  "due_date" timestamp,
  "shop_id" integer,
  "status" smallint
);
--rollback drop table orders

--changeset onironn:17
CREATE TABLE "order_details" (
  "order_detail_id" integer PRIMARY KEY,
  "order_id" integer,
  "book_id" integer,
  "book_qty" integer,
  "price" numeric
);
--rollback drop table order_details

--changeset onironn:18
CREATE TABLE "book_price_histories" (
  "book_price_history_id" integer PRIMARY KEY,
  "book_id" integer,
  "price" numeric,
  "date" date
);
--rollback drop table book_price_histories

--changeset onironn:19
CREATE TABLE "baskets" (
  "basket_id" integer PRIMARY KEY,
  "client_id" integer
);
--rollback drop table baskets

--changeset onironn:20
CREATE TABLE "books_in_basket" (
  "books_in_basket_id" integer PRIMARY KEY,
  "basket_id" integer,
  "book_id" integer,
  "book_qty" integer
);
--rollback drop table books_in_basket

--changeset onironn:21
CREATE TABLE "shop_stocks" (
  "shop_stocks_id" integer PRIMARY KEY,
  "shop_id" integer,
  "book_id" integer,
  "book_qty" integer
);
--rollback drop table shop_stocks

--changeset onironn:22
ALTER TABLE "shop_stocks"
  ADD CONSTRAINT "fk_shop_stocks_shop" FOREIGN KEY ("shop_id") REFERENCES "shops" ("shop_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_shop_stocks_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "book_price_histories"
  ADD CONSTRAINT "fk_book_price_histories_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "baskets"
  ADD CONSTRAINT "fk_baskets_client" FOREIGN KEY ("client_id") REFERENCES "clients" ("client_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "books_in_basket"
  ADD CONSTRAINT "fk_books_in_basket_basket" FOREIGN KEY ("basket_id") REFERENCES "baskets" ("basket_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_books_in_basket_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "orders"
  ADD CONSTRAINT "fk_orders_client" FOREIGN KEY ("client_id") REFERENCES "clients" ("client_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_orders_shop" FOREIGN KEY ("shop_id") REFERENCES "shops" ("shop_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "order_details"
  ADD CONSTRAINT "fk_order_details_order" FOREIGN KEY ("order_id") REFERENCES "orders" ("order_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_order_details_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "reviews"
  ADD CONSTRAINT "fk_reviews_client" FOREIGN KEY ("client_id") REFERENCES "clients" ("client_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_reviews_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE;
--rollback alter table "shop_stocks" drop constraint "fk_shop_stocks_shop";
--rollback alter table "shop_stocks" drop constraint "fk_shop_stocks_book";
--rollback alter table "book_price_histories" drop constraint "fk_book_price_histories_book";
--rollback alter table "baskets" drop constraint "fk_baskets_client";
--rollback alter table "books_in_basket" drop constraint "fk_books_in_basket_basket";
--rollback alter table "books_in_basket" drop constraint "fk_books_in_basket_book";
--rollback alter table "orders" drop constraint "fk_orders_client";
--rollback alter table "orders" drop constraint "fk_orders_shop";
--rollback alter table "order_details" drop constraint "fk_order_details_order";
--rollback alter table "order_details" drop constraint "fk_order_details_book";
--rollback alter table "reviews" drop constraint "fk_reviews_client";
--rollback alter table "reviews" drop constraint "fk_reviews_book";