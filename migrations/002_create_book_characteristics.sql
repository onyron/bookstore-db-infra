--liquibase formatted sql

--changeset onironn:2
CREATE TABLE "authors" (
  "author_id" integer PRIMARY KEY,
  "first_name" text,
  "last_name" text,
  "patronymic" text,
  "description" text
);
--rollback drop table authors

--changeset onironn:3
CREATE TABLE "book_authors" (
  "book_authors_id" integer PRIMARY KEY,
  "book_id" integer,
  "author_id" integer
);
--rollback drop table book_authors

--changeset onironn:4
CREATE TABLE "tags" (
  "tag_id" integer PRIMARY KEY,
  "name" text
);
--rollback drop table tags

--changeset onironn:5
CREATE TABLE "book_tags" (
  "book_tags_id" integer PRIMARY KEY,
  "book_id" integer,
  "tag_id" integer
);
--rollback drop table book_tags

--changeset onironn:6
CREATE TABLE "series" (
  "series_id" integer PRIMARY KEY,
  "name" text
);
--rollback drop table series

--changeset onironn:7
CREATE TABLE "publishers" (
  "publisher_id" integer PRIMARY KEY,
  "name" text
);
--rollback drop table publishers

--changeset onironn:8
CREATE TABLE "categories" (
  "category_id" integer PRIMARY KEY,
  "name" text
);
--rollback drop table categories

--changeset onironn:9
CREATE TABLE "bindings" (
  "binding_id" integer PRIMARY KEY,
  "name" text
);
--rollback drop table bindings

--changeset onironn:10
CREATE TABLE "photos" (
  "photo_id" integer PRIMARY KEY,
  "thumbnail_photo" bytea,
  "large_photo" bytea
);
--rollback drop table photos

--changeset onironn:11
ALTER TABLE "book_authors"
  ADD CONSTRAINT "fk_book_authors_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_book_authors_author" FOREIGN KEY ("author_id") REFERENCES "authors" ("author_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "book_tags"
  ADD CONSTRAINT "fk_book_tags_book" FOREIGN KEY ("book_id") REFERENCES "books" ("book_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_book_tags_tag" FOREIGN KEY ("tag_id") REFERENCES "tags" ("tag_id") DEFERRABLE INITIALLY IMMEDIATE;
ALTER TABLE "books"
  ADD CONSTRAINT "fk_books_photo" FOREIGN KEY ("photo_id") REFERENCES "photos" ("photo_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_books_publisher" FOREIGN KEY ("publisher_id") REFERENCES "publishers" ("publisher_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_books_series" FOREIGN KEY ("series_id") REFERENCES "series" ("series_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_books_binding" FOREIGN KEY ("binding_id") REFERENCES "bindings" ("binding_id") DEFERRABLE INITIALLY IMMEDIATE,
  ADD CONSTRAINT "fk_books_category" FOREIGN KEY ("category_id") REFERENCES "categories" ("category_id") DEFERRABLE INITIALLY IMMEDIATE;
--rollback alter table "book_authors" drop constraint "fk_book_authors_book";
--rollback alter table "book_authors" drop constraint "fk_book_authors_author";
--rollback alter table "book_tags" drop constraint "fk_book_tags_book";
--rollback alter table "book_tags" drop constraint "fk_book_tags_tag";
--rollback alter table "books" drop constraint "fk_books_photo";
--rollback alter table "books" drop constraint "fk_books_publisher";
--rollback alter table "books" drop constraint "fk_books_series";
--rollback alter table "books" drop constraint "fk_books_binding";
--rollback alter table "books" drop constraint "fk_books_category";