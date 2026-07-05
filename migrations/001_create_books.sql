--liquibase formatted sql

--changeset onironn:1
CREATE TABLE "books" (
  "book_id" integer PRIMARY KEY,
  "name" text,
  "price" numeric,
  "description" text,
  "publisher_id" integer,
  "series_id" integer,
  "binding_id" integer,
  "page_count" smallint,
  "publication_year" smallint,
  "isbn" text,
  "category_id" integer,
  "width" numeric,
  "height" numeric,
  "depth" numeric,
  "weight" numeric,
  "photo_id" integer
);
--rollback drop table books