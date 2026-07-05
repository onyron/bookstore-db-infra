--liquibase formatted sql

--changeset onironn:14
CREATE TABLE "clients" (
  "client_id" integer PRIMARY KEY,
  "phone" text,
  "first_name" text,
  "last_name" text,
  "patronymic" text,
  "birth_date" date
);
--rollback drop table clients